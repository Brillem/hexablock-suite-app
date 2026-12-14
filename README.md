<div align="center">

# HexaBlock Suite

**Four hexagonal puzzle games. One generic engine.**

[![CI](https://github.com/Brillem/hexablock-suite-app/actions/workflows/ci.yml/badge.svg)](https://github.com/Brillem/hexablock-suite-app/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.47.9-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart&logoColor=white)
![Unit tests](https://img.shields.io/badge/tests-unit-success)
![Integration tests](https://img.shields.io/badge/tests-integration-success)
![Widget tests](https://img.shields.io/badge/tests-widget-success)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/Brillem/hexablock-suite-app?label=Android%20APK)](https://github.com/Brillem/hexablock-suite-app/releases/latest)
[![Web](https://img.shields.io/badge/play-in%20the%20browser-blueviolet)](https://brillem.github.io/hexablock-suite-app/)

[Description](#description) ·
[Demo](#demo) ·
[Architecture](#architecture) ·
[Generic Engine](#generic-engine) ·
[Design Patterns](#design-patterns) ·
[SOLID](#solid-principles) ·
[AOP](#aop) ·
[Testing](#running-tests) ·
[Getting Started](#getting-started) ·
[Contributing](#contributing)

</div>

---

## Description

HexaBlock Suite bundles four casual puzzle games played on a hexagonal board on mobile and in the browser. All four
run on a single **generic game engine**: each game is an *instantiation* of the engine with its own cell
type, move type and rules, never a copy of it. A fifth variant reuses the generic engine and supplies its
own factory, strategies and mappers. The [extensibility guide](docs/EXTENSIBILITY.md) lists the registration
and integration points.

| Variant | Mode | Goal |
|---------|------|------|
| **Hexa Lines** | Endless, high score | Place pieces from a tray and clear full lines on any of the three axes. |
| **Hexa Merge** | Endless, high score, best tile, one undo | Slide every tile in one direction; equal tiles merge into a higher value. Reaching the 256 goal tile is announced once and play goes on until no tile can move. |
| **Hexa Sort** | 10 levels | Place color stacks; matching colors transfer in cascades until stacks complete. |
| **Hexa Fit** | 15 levels, stars, undo/redo | Cover the target figure exactly with the level's pieces, rotating them as needed. |

### Features

- Four variants on one engine, each with its own rules, scoring and progress model.
- Level selection for Sort and Fit, with locked levels that open as earlier levels are completed, and
  one to three stars per Fit level.
- Local progress in SQLite that works offline and syncs with the backend when a session is active.
- Global leaderboards per `gameId`, available to signed-in players.
- Undo (Merge, Fit) and redo (Fit), and resume of an interrupted game in every mode.
- A hand tutorial on the first play of each mode, replayable from the pause menu.
- Sound effects and background music with a mute toggle on the home screen, and English/Spanish localization.

### Scoring

Each variant scores through its own `IScorePolicy` strategy, and an `IProgressModel` decides what is saved.

| Variant | How the score is calculated | Saved progress |
|---------|----------------|----------------|
| **Hexa Lines** | One point per placed cell, plus `10 × lines² × streak` when lines clear ([`LinesScorePolicy`](lib/domain/variants/lines/lines_score_policy.dart)). | Best score ([`ScoreProgress`](lib/domain/progress/score_progress.dart)). |
| **Hexa Merge** | The sum of the values created by the merges of the turn ([`MergeScorePolicy`](lib/domain/variants/merge/merge_score_policy.dart)). | Best score and best tile, including when the player leaves a run in progress. |
| **Hexa Sort** | One point per completed stack ([`SortScorePolicy`](lib/domain/variants/sort/sort_score_policy.dart)). | Completed levels ([`LevelCompletionProgress`](lib/domain/progress/level_completion_progress.dart)). |
| **Hexa Fit** | A rating recalculated from moves and elapsed time after each accepted turn. Each contributes 50, 35, 20 or 5 points according to the level's thresholds ([`FitScorePolicy`](lib/domain/variants/fit/fit_score_policy.dart)). | Stars: 3 from 85 points, 2 from 55, otherwise 1 ([`StarLevelProgress`](lib/domain/progress/star_level_progress.dart)). |

**Tech stack:** Flutter and Dart, SQLite (`sqflite`) for local persistence, `flutter_secure_storage` for
the session token, `http` for the REST API, `audioplayers` for sound effects and background music, and English/Spanish localization.

**Backend:** a Node.js + TypeScript REST API lives in
[hexablock-suite-backend](https://github.com/Brillem/hexablock-suite-backend). It handles JWT authentication,
progress sync per `gameId`, global leaderboards and remote level definitions. The app works offline
first and syncs when a session is active.

## Demo

| Hexa Lines | Hexa Merge | Hexa Sort | Hexa Fit |
|:---:|:---:|:---:|:---:|
| <img src="docs/images/screenshots/lines.png" alt="Hexa Lines" width="200"> | <img src="docs/images/screenshots/merge.png" alt="Hexa Merge" width="200"> | <img src="docs/images/screenshots/sort.png" alt="Hexa Sort" width="200"> | <img src="docs/images/screenshots/fit.png" alt="Hexa Fit" width="200"> |
| Clear lines on three axes | Slide and merge tiles | Sort stacks by color | Fill the figure exactly |

The Merge screenshot shows an earlier HUD. The current HUD displays the 256 goal first and switches
to the best tile once the goal has been reached.

## Architecture

The app follows Robert C. Martin's **Clean Architecture**. Code is split into four concentric layers and
every dependency points inward: the domain knows nothing about Flutter, SQLite or HTTP.

<p align="center">
  <img src="docs/images/clean-architecture.png" alt="Clean Architecture layer diagram" width="720">
</p>

<p align="center"><sub>Editable source: <a href="docs/diagrams/clean-architecture.drawio"><code>docs/diagrams/clean-architecture.drawio</code></a></sub></p>

The same SQLite adapters serve mobile and web through `ISqliteDatabase`. At startup,
[`main.dart`](lib/main.dart) injects the WebAssembly-backed factory into `LocalDatabase` on the web,
where the database is stored in IndexedDB.

| Layer | Folder | Contents |
|-------|--------|----------|
| 1. Entities | [`lib/domain`](lib/domain) | Generic engine (`GameEngine`, `GameRules`, `GameBoard`, `HexGeometry`), engine states, variant strategies, score policies, progress models. Pure Dart, no imports from outer layers. |
| 2. Use cases | [`lib/application`](lib/application) | One generic use case per action (`StartRunUseCase`, `StartLevelUseCase`, `ApplyMoveUseCase`, `UndoMoveUseCase`, `SaveProgressUseCase`, ...), ports (`IProgressRepository`, `ILevelRepository`, `IAuthRepository`, ...), DTOs and aspects. |
| 3. Interface adapters | [`lib/adapters`](lib/adapters) | Repository implementations (`SqliteProgressRepository`, `HybridProgressRepository`, `OfflineFirstLevelRepository`, `HttpAuthRepository`) and mappers between domain objects and DTOs. |
| 4. Frameworks and drivers | [`lib/infrastructure`](lib/infrastructure), [`lib/ui`](lib/ui) | Flutter widgets and their controllers, `LocalDatabase`, `HttpApiClient`, `SecureTokenStorage`, and the composition root `HexaSuiteComposition`. |

The assignment places controllers among the interface adapters. Here `GameController` turns screen actions into
commands and use-case results into view state, which is that role, but it lives in `lib/ui` because it extends
Flutter's `ChangeNotifier` and reaches the use cases through `HexaSuiteComposition`. This coupling is a known
deviation, kept so the controller can drive Flutter's rebuilds directly.

The game use cases are shared across variants. `ApplyMoveUseCase` forwards the move to the active
`IGameSession`, and `GameModule` binds the domain types for each variant.

### Class diagram

<p align="center">
  <img src="docs/images/class-diagram.png" alt="Class diagram" width="900">
</p>

<p align="center"><sub>Editable source: <a href="docs/Soluci%C3%B3n%20HexaSuite.drawio"><code>docs/Solución HexaSuite.drawio</code></a>. Colors mark the layer, stereotypes mark the patterns, and UML template parameters show how each variant binds the engine's generics.</sub></p>

#### Saving progress when leaving Merge

[`GameController`](lib/ui/game/game_controller.dart) calls
[`SaveProgressSoFarUseCase`](lib/application/use_cases/saved_games/save_progress_so_far_use_case.dart),
which forwards the request through `IActiveGameSession` to the current `IGameSession`.
[`GameSession`](lib/application/session/game_session.dart) reads `getProgressSoFar()` from the current
context. [`MergeContext`](lib/domain/variants/merge/merge_context.dart) returns the score and best tile,
which the session passes to [`SaveProgressUseCase`](lib/application/use_cases/save_progress_use_case.dart)
through the callback configured by `GameModule`. The journal checkpoint separately preserves the run for
resuming, so saving a record can leave the game in progress.

## Generic Engine

The engine is parameterized by the cell content, the game state, the result and the move. It is written
once in [`lib/domain`](lib/domain) and every variant supplies concrete types.

| Generic type | Parameters | Role |
|--------------|------------|------|
| [`GameEngine`](lib/domain/engine/game_engine.dart) | `TCellValue, TContext, TResult, TMove` | Orchestrates the turn. `StateEngine` controls which operations are allowed, and `GameRules` validates the move, applies the turn strategies and evaluates the outcome. |
| [`GameRules`](lib/domain/rules/game_rules.dart) | `TCellValue, TContext, TMove` | Composes three strategies into one turn: `Movement`, `IResolutionModel`, `IScorePolicy`. |
| [`GameContext`](lib/domain/game/game_context.dart) | `TCellValue, TResult, TContext` | Board, score, move count and deep `clone()` for history. `getEndGameResult()` returns `Either<GameError, TResult>`. |
| [`IBoard` / `GameBoard`](lib/domain/board/game_board.dart) | `TCellValue` | Hexagonal board over coordinates provided by `IGeometry`. |
| [`IVariantFactory`](lib/domain/variants/i_variant_factory.dart) | `TCellValue, TContext, TConfig, TResult, TMove` | Builds the whole family of objects of one variant. |
| [`PieceSource`](lib/domain/pieces/piece_source.dart) | `TCellValue` | Supplies pieces. Seeded sources generate batches, and preloaded sources deliver a fixed list once. Fit receives its pieces directly from the level. |
| [`IScorePolicy`](lib/domain/rules/i_score_policy.dart) | `TContext` | Turns the events of a turn into a score delta. |
| [`IProgressModel`](lib/domain/progress/i_progress_model.dart) | `TResult` | Turns a game result into a progress entry, including a Merge result collected while the run is still active. |

### Type constraints and why

| Constraint | Where | Why |
|------------|-------|-----|
| `TContext extends GameContext<TCellValue, TResult, TContext>` | `GameEngine`, `IVariantFactory`, `GameModule`, `StateEngine` | F-bounded so `clone()` returns the variant's own type. `History` can store `LinesContext` or `FitContext` snapshots and give them back typed, without casts or variant checks. |
| `TContext extends GameContext<TCellValue, Object?, TContext>` | `GameRules` | The rules never read the final result, so they accept any `TResult`. This keeps the rule strategies free of progress concerns. |
| `TContext extends TrayGameContext<TCellValue, Object?, TContext>` | `DragMovement` | Placing a tray piece needs a tray. The bound lets one placement strategy serve Lines and Sort, and the compiler rejects it for Merge and Fit, which have no tray. |
| No bound on `TCellValue`; a copy function instead | `BoardBuilder`, `TrayGameContext.copyTray` | Cell values include `int`, which cannot implement a project interface. Passing `TCellValue Function(TCellValue)` gives deep copies of `Stack` cells while keeping `int` and `Color` usable. |

### How each variant instantiates the engine

| Variant | Factory | `TCellValue` | `TContext` | `TConfig` | `TResult` | `TMove` |
|---------|---------|--------------|------------|-----------|-----------|---------|
| Hexa Lines | [`LinesFactory`](lib/domain/variants/lines/lines_factory.dart) | `Color` | `LinesContext` | `LinesConfig` | `ScoreResult` | `PlacePiece` |
| Hexa Merge | [`MergeFactory`](lib/domain/variants/merge/merge_factory.dart) | `int` | `MergeContext` | `MergeConfig` | `ScoreResult` | `SlideTile` |
| Hexa Sort | [`SortFactory`](lib/domain/variants/sort/sort_factory.dart) | `Stack` | `SortContext` | `SortLevel` | `SortResult` | `PlacePiece` |
| Hexa Fit | [`FitFactory`](lib/domain/variants/fit/fit_factory.dart) | `int` | `FitContext` | `FitLevel` | `FitResult` | `FitMove` |

<p align="center">
  <img src="docs/images/extensibility.png" alt="Extensibility diagram" width="760">
</p>

<p align="center"><sub>Editable source: <a href="docs/diagrams/extensibility.drawio"><code>docs/diagrams/extensibility.drawio</code></a></sub></p>

To add a fifth variant, follow the step-by-step guide in **[docs/EXTENSIBILITY.md](docs/EXTENSIBILITY.md)**.

## Design Patterns

Strategy and Abstract Factory carry the engine's variability. The other patterns solve a concrete problem
named in the table.

| Pattern | Category | Where | Why |
|---------|----------|-------|-----|
| **Abstract Factory** | Creational | [`IVariantFactory`](lib/domain/variants/i_variant_factory.dart), [`LinesFactory`](lib/domain/variants/lines/lines_factory.dart), [`MergeFactory`](lib/domain/variants/merge/merge_factory.dart), [`SortFactory`](lib/domain/variants/sort/sort_factory.dart), [`FitFactory`](lib/domain/variants/fit/fit_factory.dart) | Each variant produces a coherent family: board, initial state, rules, piece source, history and progress model. Mixing families is impossible by type. |
| **Factory Method** | Creational | [`PieceFactory`](lib/domain/pieces/piece_factory.dart) and its subclasses | Each variant decides how a seeded number becomes a piece, so seeded sources stay generic. |
| **Builder** | Creational | [`BoardBuilder`](lib/domain/board/board_builder.dart) | Boards are assembled step by step from a radius or a custom level shape, with initial values. |
| **Prototype** | Creational | [`GameContext.clone`](lib/domain/game/game_context.dart) | The engine copies the state before each move for undo and safe reads, without knowing the variant. |
| **Decorator** | Structural | [`AspectDecorator`](lib/application/aspects/authorized_command_handler.dart), [`journaled_command_handlers.dart`](lib/application/aspects/journaled_command_handlers.dart) | Adds authorization and save-game journaling around use cases without changing them (see [AOP](#aop)). |
| **Adapter** | Structural | [`SqliteProgressRepository`](lib/adapters/progress/sqlite_progress_repository.dart), [`HttpAuthRepository`](lib/adapters/auth/http_auth_repository.dart), [`SecureTokenStorage`](lib/infrastructure/storage/secure_token_storage.dart) | Wraps `sqflite`, `http` and `flutter_secure_storage` behind the application's ports. |
| **Facade** | Structural | [`HexaSuiteComposition`](lib/infrastructure/hexa_suite_composition.dart) | The UI reaches every use case through one object exposed by `SuiteScope`, not through the wiring behind it. |
| **Strategy** | Behavioral | [`Movement`](lib/domain/rules/movement.dart), [`IResolutionModel`](lib/domain/rules/i_resolution_model.dart), [`IScorePolicy`](lib/domain/rules/i_score_policy.dart), [`IPieceRotation`](lib/domain/rules/i_piece_rotation.dart), [`PieceSource`](lib/domain/pieces/piece_source.dart), [`IProgressModel`](lib/domain/progress/i_progress_model.dart) | `GameRules` composes movement, resolution and scoring. Fit supplies rotation to `DragAndReplaceMovement`, and `SaveProgressUseCase` uses the variant's progress model. Factories configure piece supply where needed. |
| **State** | Behavioral | [`StateEngine`](lib/domain/engine/state_engine.dart), `PlayingState`, `ResolvingState`, `PausedState`, `VictoryState`, `DefeatState` | The state controls admission of moves, pause and resume, and access to the final result. The engine also checks state when deciding whether undo or redo is available. |
| **Memento** | Behavioral | [`History`](lib/domain/engine/history.dart) | Stores context snapshots for undo/redo; depth and redo are configured per variant (Fit: full undo/redo, Merge: one undo). |
| **Command** | Behavioral | [`ICommandHandler`](lib/application/ports/i_command_handler.dart), [`command_dtos.dart`](lib/application/dtos/command_dtos.dart) | Start run, start level, apply move, undo, redo and the leaderboard query use `ICommandHandler`, so decorators can wrap them. `ResumeGameUseCase` exposes `execute(HexaModes)` and calls the start, move and history handlers to replay the saved journal. |
| **Iterator** | Behavioral | [`BoardIterator`](lib/domain/board/board_iterator.dart), `LinealIterator`, `NeighborhoodIterator` | Walks the board along an axis or a neighborhood without exposing its storage. |
| **Observer** | Behavioral | [`GameController`](lib/ui/game/game_controller.dart) (`ChangeNotifier`) | Screens rebuild when the controller publishes a new snapshot and the events of the last turn. |

<details>
<summary><b>Abstract Factory and Strategy in code</b></summary>

Each variant implements one factory that builds its whole family of objects:

```dart
// lib/domain/variants/i_variant_factory.dart
abstract interface class IVariantFactory<TCellValue,
    TContext extends GameContext<TCellValue, TResult, TContext>, TConfig, TResult, TMove> {
  IBoard<TCellValue> createBoard(TConfig config);
  TContext createInitialState(IBoard<TCellValue> board, TConfig config);
  GameRules<TCellValue, TContext, TMove> createRules(TConfig config);
  PieceSource<TCellValue>? createPieceSource(TConfig config);
  History<TContext>? createHistory(); // null: the variant has no undo
  IProgressModel<TResult> createProgressModel();
}
```

The rules it returns compose one strategy per concern, so the engine never asks which variant is playing:

```dart
// lib/domain/variants/lines/lines_factory.dart
GameRules<Color, LinesContext, PlacePiece> createRules(LinesConfig config) => GameRules(
      movement: const DragMovement<Color, LinesContext>(),
      resolutionModel: LinesResolution(geometry: geometry, pieceSource: _sourceFor(config)),
      scorePolicy: const LinesScorePolicy(),
    );
```
</details>

## SOLID Principles

<details open>
<summary><b>S — Single Responsibility</b></summary>

Merge keeps scoring in [`MergeScorePolicy`](lib/domain/variants/merge/merge_score_policy.dart),
turn resolution and game-over detection in [`MergeResolution`](lib/domain/variants/merge/merge_resolution.dart),
and persistence in the progress repository. The score policy calculates the point delta from merge events.

```dart
// lib/domain/variants/merge/merge_score_policy.dart
final class MergeScorePolicy implements IScorePolicy<MergeContext> {
  @override
  int calculateScoreDelta(MergeContext context, List<GameEvent> events) =>
      events.whereType<TilesMerged>().fold<int>(0, (sum, event) => sum + event.value);
}
```
</details>

<details>
<summary><b>O — Open/Closed</b></summary>

[`GameEngine`](lib/domain/engine/game_engine.dart) and the generic use cases are closed for modification. A new
variant adds its own `IVariantFactory` implementation, strategies and mappers, then registers its module in
[`HexaSuiteComposition`](lib/infrastructure/hexa_suite_composition.dart) and the integration points listed in
the [extensibility guide](docs/EXTENSIBILITY.md). No existing engine, use case or variant class changes:

```dart
// lib/domain/engine/game_engine.dart: the engine is written once over the type parameters
final class GameEngine<TCellValue, TContext extends GameContext<TCellValue, TResult, TContext>,
    TResult, TMove> { ... }
```
</details>

<details>
<summary><b>L — Liskov Substitution</b></summary>

[`BoardBuilder.withShape`](lib/domain/board/board_builder.dart) accepts an `IBoardShapeSpec` and calls
`applyTo()` on it. [`RadiusBoardShape`](lib/domain/board/radius_board_shape.dart) adds cells by radius,
and [`CustomBoardShape`](lib/domain/board/custom_board_shape.dart) adds explicit coordinates. Either
implementation satisfies the shape contract, and the caller then uses the same `build()` operation.
</details>

<details>
<summary><b>I — Interface Segregation</b></summary>

The rules are split into small interfaces (`Movement`, `IResolutionModel`, `IScorePolicy`, `IPieceRotation`)
instead of one large rules interface. Optional capabilities stay optional: `createHistory()` returns `null`
for Lines and Sort, so they implement no undo, and only Fit depends on
[`IElapsedTime`](lib/domain/variants/fit/i_elapsed_time.dart):

```dart
// lib/domain/variants/lines/lines_factory.dart          // lib/domain/variants/merge/merge_factory.dart
History<LinesContext>? createHistory() => null;          History<MergeContext>? createHistory() =>
                                                             History(maxDepth: 1, allowRedo: false);
```
</details>

<details>
<summary><b>D — Dependency Inversion</b></summary>

Use cases depend on ports defined in the application layer. [`ApplyMoveUseCase`](lib/application/use_cases/apply_move_use_case.dart)
depends on `IActiveGameSession`, and [`SaveProgressUseCase`](lib/application/use_cases/save_progress_use_case.dart)
on [`IProgressRepository`](lib/application/ports/i_progress_repository.dart). The concrete
`HybridProgressRepository`, `SqliteProgressRepository` and `StopwatchElapsedTime` are injected in
[`main.dart`](lib/main.dart):

```dart
// lib/application/use_cases/save_progress_use_case.dart
final class SaveProgressUseCase<TResult> {
  SaveProgressUseCase(this._model, this._repository, {this.playerId = localPlayerId});

  final IProgressModel<TResult> _model;   // domain strategy
  final IProgressRepository _repository;  // port, implemented in lib/adapters
```
</details>

## AOP

Cross-cutting concerns are implemented without an AOP library, using the **Decorator** pattern over the
generic use-case interface [`ICommandHandler<TCommand, TResult>`](lib/application/ports/i_command_handler.dart).
Every aspect extends [`AspectDecorator`](lib/application/aspects/authorized_command_handler.dart), holds the
next handler, and adds behavior before or after delegating. Use cases contain no aspect code; the aspects are
composed in [`HexaSuiteComposition`](lib/infrastructure/hexa_suite_composition.dart).

| Aspect | Class | Applies to | Behavior |
|--------|-------|------------|----------|
| Security and authorization | [`AuthorizedCommandHandler`](lib/application/aspects/authorized_command_handler.dart) + [`AuthenticatedCommandAuthorization`](lib/application/aspects/authenticated_command_authorization.dart) | `GetLeaderboardUseCase`, `UndoMoveUseCase` | Checks the policy injected for that handler. The application requires authentication for leaderboards and supplies a policy that allows undo by default. |
| Save-game journaling | [`JournaledStartRun`, `JournaledStartLevel`, `JournaledApplyMove`, `JournaledHistoryStep`](lib/application/aspects/journaled_command_handlers.dart) | Start, move, undo, redo | Records each accepted step in the `GameJournal`, so an interrupted game can be resumed. |

```dart
// lib/infrastructure/hexa_suite_composition.dart
undoMove: JournaledHistoryStep(
  AuthorizedCommandHandler(undoMove, undoAuthorization ?? _AllowUndo()),
  journal,
  const UndoneStep(),
),
```

Journaling wraps the shared game commands across variants. Authorization wraps the leaderboard and undo handlers with their respective policies.

## Running Tests

```bash
flutter test               # full suite
flutter test test/domain   # one folder
flutter test --coverage    # same command CI runs
```

| Type | Location | What it covers |
|------|----------|----------------|
| Unit | [`test/domain`](test/domain), [`test/application`](test/application) | Variant rules, cells and every use case, with fakes for ports. |
| Integration | [`test/adapters`](test/adapters), [`test/infrastructure`](test/infrastructure) | SQLite repositories on an in-memory database (`sqflite_common_ffi`) and HTTP adapters against a test client. |
| Widget | [`test/ui`](test/ui) | Screens, board rendering, controllers and tutorial overlays. |
| Save and resume flows | [`resume_game_use_case_test.dart`](test/application/resume_game_use_case_test.dart), [`sqlite_saved_game_store_test.dart`](test/adapters/saved_games/sqlite_saved_game_store_test.dart) | A game is journaled, stored per mode and replayed to its saved state, including Fit's clock and undo/redo. |
| Architecture | [`test/architecture`](test/architecture) | Domain, application and adapters import no outer layer. |

Contract tests against the backend (Pact) are not implemented; the HTTP adapters are tested with a fake
HTTP client.

Tests follow Arrange-Act-Assert (Given/When/Then), use the `should_[result]_when_[condition]` naming
convention and share fixtures through Object Mothers and Testing APIs in [`test/_support`](test/_support).
See [docs/testing-architecture.md](docs/testing-architecture.md).

**CI:** [`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs on every pull request and push to `main`:
`dart format` check, `flutter analyze` and `flutter test --coverage`.

## Getting Started

### Prerequisites

- Flutter SDK **3.47.9** (stable), the version CI uses
- Node.js **22.12+** and npm, for the commit-message hook
- Android Studio (Android SDK) or Xcode (iOS) for a device or emulator
- Chrome, for the web version

### Installation

```bash
git clone https://github.com/Brillem/hexablock-suite-app.git
cd hexablock-suite-app
npm install          # installs the commitlint Git hook
flutter pub get
flutter run
```

Run `flutter pub get` with the SDK version used by CI after updating the checkout. It resolves the SQLite
web driver declared in `pubspec.yaml` and can refresh `pubspec.lock` when the recorded dependencies lag the manifest.

The app plays fully offline. To enable login, sync and leaderboards, run the
[backend](https://github.com/Brillem/hexablock-suite-backend) and point the app at it
(defaults to `http://localhost:3000`):

```bash
flutter run --dart-define=API_BASE_URL=http://<host>:3000
```

### Download the Android build

Each [GitHub Release](https://github.com/Brillem/hexablock-suite-app/releases/latest) attaches
`hexablock-suite-vX.Y.Z.apk`, built against the deployed backend, with its SHA-256 checksum. Install it on an
Android device that allows apps from unknown sources.

### Play in the browser

The web version runs at **<https://brillem.github.io/hexablock-suite-app/>**, built against the deployed
backend. It is the way to play on an iPhone: open the link in Safari and use **Share → Add to Home Screen**
to launch it like an app. Local data lives in the browser's storage on that device, and the music starts
after the first tap because browsers block audio until the player interacts.

Browsers have no native SQLite, so the web version runs the same database as WebAssembly through
[`sqflite_common_ffi_web`](https://pub.dev/packages/sqflite_common_ffi_web) and keeps it in IndexedDB.
[`main.dart`](lib/main.dart) passes that factory to `LocalDatabase` on the web; the SQL code is shared with
Android and iOS. To run the web version locally, generate its SQLite files first (they are not committed):

```bash
dart run sqflite_common_ffi_web:setup
flutter run -d chrome
```

### Publishing a release

[`.github/workflows/release.yml`](.github/workflows/release.yml) runs when a `v*` tag is pushed. It analyzes
and tests the app, builds the release APK with `--dart-define=API_BASE_URL` set to the repository variable
`API_BASE_URL` (the backend's `https` URL), and publishes the APK as a GitHub Release with generated notes.

1. Set the repository variable once: **Settings → Secrets and variables → Actions → Variables →
   `API_BASE_URL`**.
2. Make `version:` in [`pubspec.yaml`](pubspec.yaml) match the release, for example `1.0.0+1`.
3. Tag the merged `main` and push the tag:

```bash
git tag v1.0.0 origin/main
git push origin v1.0.0
```

The workflow stops before building if the tag does not match the `pubspec.yaml` version or if
`API_BASE_URL` is not an `https` URL. The APK is signed with Flutter's debug key, which is enough for
sideloading but not for the Play Store.

### Publishing the web version

[`.github/workflows/pages.yml`](.github/workflows/pages.yml) runs on every push to `main` and can also be
started by hand from the **Actions** tab. It builds the web app with the same `API_BASE_URL` variable and
publishes `build/web` on GitHub Pages. GitHub Pages must use **GitHub Actions** as its source: **Settings →
Pages → Build and deployment → Source**.

The Android application ID is `com.hexablocksuite.hexablock_suite`. Level files live in [`assets/levels`](assets/levels).

## AI Usage Documentation

AI tools were used under the course's mandatory documentation policy. Every relevant use, with prompts,
results, corrections and errors found, is recorded in **[AI_USAGE.md](AI_USAGE.md)**.

## Contributing

### Commit convention

Commit messages are written in English and follow [Conventional Commits](https://www.conventionalcommits.org/).
The `commit-msg` hook ([`.husky/commit-msg`](.husky/commit-msg)) runs commitlint and rejects other formats.

```text
feat(engine): add generic HexBoard with axial coordinates
fix(hexa-merge): correct slide direction on north-west axis
test(engine): add unit tests for GameEngine with fake cell type
docs(readme): add extensibility guide
```

### Branch and pull request workflow

1. `main` is protected: no direct pushes.
2. Create one branch per change: `feat/<scope>-<short-name>`, `fix/<scope>-<short-name>` or `docs/<short-name>`.
3. Open a pull request to `main`, keep it small and focused, and wait for CI to pass.
4. Merge after at least one approval.

## License

Released under the [MIT License](LICENSE).
