# Extensibility Guide

This guide explains how to add a fifth game variant to HexaSuite. It uses a hypothetical
**Hexa Fill** as the worked example and links every step to the real classes in `lib/`.

**Summary:** a new variant is a new set of classes. You implement the engine's extension
points in a new folder, add one mapper class, and register the variant in a few places listed
below. The generic engine, the generic rules, the session and the use cases do not change.

<p align="center">
  <img src="images/extensibility.png" alt="Extensibility diagram" width="760">
</p>
<p align="center"><sub>Editable source: <a href="diagrams/extensibility.drawio"><code>docs/diagrams/extensibility.drawio</code></a></sub></p>

## How the engine stays generic

[`GameEngine`](../lib/domain/engine/game_engine.dart) runs the game loop of every variant.
It never asks which variant it runs. Type parameters fix the variant's types, and
[`GameRules`](../lib/domain/rules/game_rules.dart) holds the variant's behavior as three
strategies. Each variant supplies its objects through one Abstract Factory,
[`IVariantFactory`](../lib/domain/variants/i_variant_factory.dart).
[`GameModule`](../lib/application/session/game_module.dart) asks the factory for those objects
and builds the engine and the session. No code in the engine, the rules or the session
branches on the variant.

```text
UI ──StartRunCommand──▶ StartRunUseCase ──▶ GameModuleRegistry.select(mode)
                                              │
                                              ▼
                         GameModule<TDetails, TCellValue, TContext, TConfig, TResult, TMove>
                           │ asks IVariantFactory for: board, context, rules, history
                           ▼
                         GameEngine<TCellValue, TContext, TResult, TMove>
                           └─ GameRules = Movement + IResolutionModel + IScorePolicy
```

## Extension points

A new variant implements or extends these types. All type parameters are listed with their
bounds.

| Extension point | Type parameters and bounds | What the variant provides |
|---|---|---|
| [`IVariantFactory`](../lib/domain/variants/i_variant_factory.dart) | `TCellValue`, `TContext extends GameContext<TCellValue, TResult, TContext>`, `TConfig`, `TResult`, `TMove` | The Abstract Factory that creates the board, initial context, rules, piece source, history and progress model |
| [`GameContext`](../lib/domain/game/game_context.dart) | `TCellValue`, `TResult`, `TContext extends GameContext<TCellValue, TResult, TContext>` | The variant state: `clone()` and `getEndGameResult()` |
| [`TrayGameContext`](../lib/domain/game/tray_game_context.dart) (optional) | Same bounds as `GameContext` | A context with a piece tray, so [`DragMovement`](../lib/domain/rules/drag_movement.dart) can be reused |
| [`Movement`](../lib/domain/rules/movement.dart) | `TCellValue`, `TContext`, `TMove` | Strategy: validate and apply a move |
| [`IResolutionModel`](../lib/domain/rules/i_resolution_model.dart) | `TCellValue`, `TContext` | Strategy: resolve the board after a move and decide victory or defeat |
| [`IScorePolicy`](../lib/domain/rules/i_score_policy.dart) | `TContext` | Strategy: score the events of one turn |
| [`IProgressModel`](../lib/domain/progress/i_progress_model.dart) | `TResult` | Strategy: translate the final result into a stored [`ProgressEntry`](../lib/domain/progress/progress_entry.dart) |
| [`PieceFactory`](../lib/domain/pieces/piece_factory.dart) (if the variant has pieces) | `TCellValue` | Creates pieces for a [`SeededPieceSource`](../lib/domain/pieces/piece_source.dart) |
| [`ILevel`](../lib/domain/levels/i_level.dart) (level-based variants only) | `TCellValue` | The designed level used as `TConfig` |
| [`IStartGameMapper`](../lib/application/ports/i_mappers.dart) and [`IMoveMapper`](../lib/application/ports/i_mappers.dart) | `TDetails`, `TContext`, `TConfig` / `TMove` | Adapter ports. Implement them with the generic [`StartGameMapper`](../lib/adapters/mappers/start_game_mapper.dart) and [`MoveMapper`](../lib/adapters/mappers/start_game_mapper.dart) |

### Why each bound exists

- **`TContext extends GameContext<TCellValue, TResult, TContext>`** is a self-referencing
  (F-bounded) type. `clone()` returns the concrete context type, so `GameEngine` and
  [`History<TContext>`](../lib/domain/engine/history.dart) store copies (Prototype) without
  casts. The bound also links the context to its cell type and result type. The engine can then
  return `TResult` from `getEndGameResult()` without knowing the variant.
- **`GameRules` bounds the context as `GameContext<TCellValue, Object?, TContext>`.** The rules
  never read the result type, so they accept any result type.
- **`DragMovement` bounds the context as `TrayGameContext<TCellValue, Object?, TContext>`.**
  It needs `findTrayPiece` and `removeTrayPiece`. Lines and Sort share it for this reason, and
  a new tray variant can share it too.
- **`TConfig`, `TResult` and `TMove` have no bounds.** A configuration can be a run option such
  as [`LinesConfig`](../lib/domain/variants/lines/lines_config.dart) or a designed level such as
  [`SortLevel`](../lib/domain/variants/sort/sort_level.dart). A move is any value that the
  variant's `Movement` validates. Neither needs a common base class.
- **`TDetails` (in `GameModule` and `IStartGameMapper`) is the DTO the UI sends to start a
  game.** The mapper converts it into `TConfig`, so the domain never depends on DTOs.

### How the four variants bind the generics

| Variant | `TCellValue` | `TContext` | `TConfig` | `TResult` | `TMove` | Movement | History |
|---|---|---|---|---|---|---|---|
| [Lines](../lib/domain/variants/lines/lines_factory.dart) | `Color` | `LinesContext` | `LinesConfig` | `ScoreResult` | `PlacePiece` | `DragMovement` | none |
| [Merge](../lib/domain/variants/merge/merge_factory.dart) | `int` | `MergeContext` | `MergeConfig` | `ScoreResult` | `SlideTile` | `MergeSlideMovement` | one undo, no redo |
| [Sort](../lib/domain/variants/sort/sort_factory.dart) | `Stack` | `SortContext` | `SortLevel` | `SortResult` | `PlacePiece` | `DragMovement` | none |
| [Fit](../lib/domain/variants/fit/fit_factory.dart) | `int` | `FitContext` | `FitLevel` | `FitResult` | `FitMove` | `DragAndReplaceMovement` | unlimited |

## Adding a new variant: Hexa Fill

**Rules of the example:** the player places tray pieces on an empty radius-3 board. No lines
clear. The player wins when every cell is filled and loses when no tray piece fits. Each placed
cell scores one point. Fill is an endless-run variant: it starts from a seed, like Lines, and
plays no predefined levels.

Fill is close to Lines, so it reuses `Color`, `PlacePiece`, `DragMovement`, `ScoreResult`,
[`ScoreProgress`](../lib/domain/progress/score_progress.dart) and the
[`PiecePlaced`](../lib/domain/events/piece_placed.dart) event. A variant with new rules writes
its own versions of these classes in the same places.

### Step 1: Write the domain classes (new files only)

Create the folder `lib/domain/variants/fill/` with these files:

| New file | Class | Extends or implements |
|---|---|---|
| `fill_config.dart` | `FillConfig` (holds `seed`) | No base class (`TConfig`) |
| `fill_context.dart` | `FillContext` | `TrayGameContext<Color, ScoreResult, FillContext>` |
| `fill_resolution.dart` | `FillResolution` | `IResolutionModel<Color, FillContext>` |
| `fill_score_policy.dart` | `FillScorePolicy` | `IScorePolicy<FillContext>` |
| `fill_piece_factory.dart` | `FillPieceFactory` | `PieceFactory<Color>` |
| `fill_factory.dart` | `FillFactory` | `IVariantFactory<Color, FillContext, FillConfig, ScoreResult, PlacePiece>` |

Fill needs no `Movement` class because it reuses `DragMovement<Color, FillContext>`. A variant
with a different move would also add `fill_movement.dart` implementing
`Movement<Color, FillContext, TMove>`. That variant would also add a move class in
`lib/domain/moves/` (see [`SlideTile`](../lib/domain/moves/slide_tile.dart)).

Model the context on [`LinesContext`](../lib/domain/variants/lines/lines_context.dart):

```dart
final class FillContext
    extends TrayGameContext<Color, ScoreResult, FillContext> {
  FillContext({required super.board, required super.tray, super.currentScore, super.moves});

  @override
  FillContext clone() => FillContext(
    board: board.clone(),
    tray: copyTray((color) => color),
    currentScore: currentScore,
    moves: moves,
  );

  @override
  Either<GameError, ScoreResult> getEndGameResult(GameOutcome outcome) =>
      outcome == GameOutcome.playing
      ? const Left(GameError('The game has not ended'))
      : Right(ScoreResult(finalScore: currentScore));
}
```

The resolution decides the outcome. It refills the tray like
[`LinesResolution`](../lib/domain/variants/lines/lines_resolution.dart) and reuses
`DragMovement.fits`:

```dart
final class FillResolution implements IResolutionModel<Color, FillContext> {
  FillResolution({required this.pieceSource});

  final PieceSource<Color> pieceSource;

  @override
  TurnStepResult<FillContext> checkResolution(FillContext context) {
    if (context.isTrayEmpty()) context.refillTray(pieceSource.getNextPieces());
    return TurnStepResult(context: context, events: const []);
  }

  @override
  GameOutcome checkEndGame(FillContext context) {
    final positions = context.board.getPositions();
    if (positions.every((cell) => context.board.getValue(cell) != null)) {
      return GameOutcome.victory;
    }
    final canPlay = context.tray.any(
      (piece) => positions.any((anchor) => DragMovement.fits(context, piece, anchor)),
    );
    return canPlay ? GameOutcome.playing : GameOutcome.defeat;
  }
}
```

The factory combines all the parts. Model it on
[`LinesFactory`](../lib/domain/variants/lines/lines_factory.dart), including the shared
seeded piece source:

```dart
@override
GameRules<Color, FillContext, PlacePiece> createRules(FillConfig config) => GameRules(
  movement: const DragMovement<Color, FillContext>(),
  resolutionModel: FillResolution(pieceSource: _sourceFor(config)),
  scorePolicy: const FillScorePolicy(),
);

@override
History<FillContext>? createHistory() => null; // or History<FillContext>() for undo

@override
IProgressModel<ScoreResult> createProgressModel() => const ScoreProgress();
```

### Step 2: Write the DTOs and mappers (new files only)

| New file | Contents |
|---|---|
| `lib/application/dtos/fill_dtos.dart` | `FillOptionsDto` (the `seed` the UI sends, used as `TDetails`) and, if the HUD needs extra state, a `FillStateDetailsDto` for [`VariantStateDto`](../lib/application/dtos/snapshot_dtos.dart) |
| `lib/adapters/mappers/fill_mappers.dart` | `FillMappers`: a `StartGameMapper<FillOptionsDto, FillContext, FillConfig>` and a `MoveMapper<PlacePiece>` |

Model `FillMappers` on [`LinesMappers`](../lib/adapters/mappers/lines_mappers.dart).
Build the snapshot with the shared helpers in
[`SnapshotMapping`](../lib/adapters/mappers/snapshot_mapping.dart) (`board`, `piece`,
`color`). Reuse `LinesMappers.placePiece` for moves, as
[`SortMappers`](../lib/adapters/mappers/sort_mappers.dart) does. Fill emits only `PiecePlaced`,
so [`HexEventMapper`](../lib/adapters/mappers/event_mapper.dart) already maps its events. A
variant with a new event adds a `GameEvent` subclass and a DTO, and also adds one case to
`HexEventMapper`.

### Step 3: Register the variant (the only edits to existing files)

These are the places that list modes explicitly. Each edit adds an entry and changes no
existing logic.

| File | Edit |
|---|---|
| [`lib/domain/game/hexa_modes.dart`](../lib/domain/game/hexa_modes.dart) | Add `hexaFill` to `HexaModes` |
| [`lib/infrastructure/hexa_suite_composition.dart`](../lib/infrastructure/hexa_suite_composition.dart) | Create `FillFactory(geometry)` and add one `GameModuleRegistry` entry (below) |
| [`lib/adapters/saved_games/saved_game_codec.dart`](../lib/adapters/saved_games/saved_game_codec.dart) | Encode and decode `FillOptionsDto` in `_encodeOptions` / `_decodeOptions`, so a run can be resumed |
| [`lib/adapters/progress/progress_api_mapper.dart`](../lib/adapters/progress/progress_api_mapper.dart) and [`lib/adapters/leaderboard/leaderboard_mapper.dart`](../lib/adapters/leaderboard/leaderboard_mapper.dart) | Map `hexaFill` to its backend game id (for example `'fill'`). The backend must accept that id |
| UI: [`game_routes.dart`](../lib/ui/screens/game_routes.dart), [`home_screen.dart`](../lib/ui/screens/home_screen.dart), [`leaderboard_screen.dart`](../lib/ui/screens/leaderboard_screen.dart), [`game_hud.dart`](../lib/ui/game/game_hud.dart) (`ModeAccent`), [`app_en.arb`](../lib/l10n/app_en.arb) / [`app_es.arb`](../lib/l10n/app_es.arb) | Add `GameRoutes.fill()` with the existing `TrayGameScreen`, a home card with its tagline and summary case, and a leaderboard tab |

The composition root entry follows the same pattern as the other four:

```dart
final fill = FillFactory(geometry);
// inside GameModuleRegistry({...}):
HexaModes.hexaFill: (
  GameStartKind.run,
  RegisteredGameModule<FillOptionsDto>(
    GameModule(
      factory: fill,
      mapper: FillMappers.start,
      moves: FillMappers.moves,
      activeSession: session,
      events: const HexEventMapper(),
      saveProgress: SaveProgressUseCase(fill.createProgressModel(), progress),
    ).start,
  ),
),
```

The compiler finds most of these edits for you. `ProgressApiMapper`, `LeaderboardMapper` and
`HomeScreen._open` switch exhaustively over `HexaModes`, so `flutter analyze` reports each one
after you add `hexaFill`. Two switches have a default branch, so the compiler does not report
them. Check them by hand:

- `HomeScreen._load` sends unknown modes to `LevelsSummary`. Add a
  `ScoreSummary` case for Fill.
- `GameRoutes._level` sends unknown level modes to the Sort screen. This matters only for a
  level-based variant.

### Step 4: Extra steps for a level-based variant

If the fifth variant plays designed levels, like Sort and Fit, also make these changes:

1. Make `TConfig` a subclass of `ILevel<TCellValue>`, as in
   [`FitLevel`](../lib/domain/variants/fit/fit_level.dart), and register it with
   `GameStartKind.level` and `RegisteredGameModule<LevelDto<FillLevelDetailsDto>>`.
2. Add the mode's game id to
   [`LevelGameIds`](../lib/application/levels/level_game_ids.dart). Add a `FillLevelDetailsDto`
   in a new DTO file. Add a parsing case to `JsonLevelRepository.parseLevelJson` in
   [`json_level_repository.dart`](../lib/adapters/levels/json_level_repository.dart).
3. Add the JSON files under `assets/levels/fill/`, list them in `assets/levels/index.json`,
   and declare the folder in `pubspec.yaml`.
4. If the leaderboard ranks per level, add the mode to the level-mode checks (`requiresLevel` in
   [`GetLeaderboardUseCase`](../lib/application/use_cases/get_leaderboard_use_case.dart), `isLevelMode` in
   [`HttpLeaderboardRepository`](../lib/adapters/leaderboard/http_leaderboard_repository.dart)).

### Step 5: Test the new variant

Add tests under `test/domain/variants/fill/` for `FillResolution` (victory, defeat, tray
refill) and `FillScorePolicy`, plus a mapper test. The generic engine does not change, so the
new tests cover only Fill's rules.

## Files that must not change

These files make up the generic core. A new variant never edits them:

| Area | Files |
|---|---|
| Engine and state machine | everything in [`lib/domain/engine/`](../lib/domain/engine/): `GameEngine`, `StateEngine`, `PlayingState`, `ResolvingState`, `PausedState`, `VictoryState`, `DefeatState`, `History` |
| Generic rules and strategy contracts | [`game_rules.dart`](../lib/domain/rules/game_rules.dart), [`movement.dart`](../lib/domain/rules/movement.dart), [`i_resolution_model.dart`](../lib/domain/rules/i_resolution_model.dart), [`i_score_policy.dart`](../lib/domain/rules/i_score_policy.dart), [`drag_movement.dart`](../lib/domain/rules/drag_movement.dart) |
| Abstract Factory and contexts | [`i_variant_factory.dart`](../lib/domain/variants/i_variant_factory.dart), [`game_context.dart`](../lib/domain/game/game_context.dart), [`tray_game_context.dart`](../lib/domain/game/tray_game_context.dart) |
| Board, pieces, progress | [`lib/domain/board/`](../lib/domain/board/), [`piece_factory.dart`](../lib/domain/pieces/piece_factory.dart), [`piece_source.dart`](../lib/domain/pieces/piece_source.dart), [`i_progress_model.dart`](../lib/domain/progress/i_progress_model.dart) |
| Generic session | [`game_module.dart`](../lib/application/session/game_module.dart), [`game_module_registry.dart`](../lib/application/session/game_module_registry.dart), [`game_session.dart`](../lib/application/session/game_session.dart) |
| Generic use cases | [`StartRunUseCase`](../lib/application/use_cases/start_run_use_case.dart), [`StartLevelUseCase`](../lib/application/use_cases/start_level_use_case.dart), [`ApplyMoveUseCase`](../lib/application/use_cases/apply_move_use_case.dart), [`UndoMoveUseCase`](../lib/application/use_cases/undo_move_use_case.dart), [`RedoMoveUseCase`](../lib/application/use_cases/redo_move_use_case.dart), [`SaveProgressUseCase`](../lib/application/use_cases/save_progress_use_case.dart) |
| Aspects (decorators) | [`lib/application/aspects/`](../lib/application/aspects/): `AuthorizedCommandHandler`, `JournaledStartRun`, `JournaledStartLevel`, `JournaledApplyMove`, `JournaledHistoryStep` |
| Ports and generic mappers | [`i_mappers.dart`](../lib/application/ports/i_mappers.dart), [`i_game_module.dart`](../lib/application/ports/i_game_module.dart), [`start_game_mapper.dart`](../lib/adapters/mappers/start_game_mapper.dart), [`snapshot_mapping.dart`](../lib/adapters/mappers/snapshot_mapping.dart) |
| Existing variants | [`lib/domain/variants/lines/`](../lib/domain/variants/lines/), [`merge/`](../lib/domain/variants/merge/), [`sort/`](../lib/domain/variants/sort/), [`fit/`](../lib/domain/variants/fit/) |

## Design principles behind it

- **Open/Closed:** a variant is added by writing new classes. The core does not change.
  The edits in Step 3 only register the new mode.
- **Abstract Factory:** `IVariantFactory` creates the whole set of objects for one variant, so
  the parts always match. `GameModule` depends only on the interface.
- **Strategy:** `Movement`, `IResolutionModel`, `IScorePolicy`, `IProgressModel` and
  [`IPieceRotation`](../lib/domain/rules/i_piece_rotation.dart) hold the behavior that differs.
  `GameRules` combines them.
- **Dependency inversion:** the domain defines the ports. The composition root
  [`HexaSuiteComposition`](../lib/infrastructure/hexa_suite_composition.dart) is the only place
  that names every variant.
