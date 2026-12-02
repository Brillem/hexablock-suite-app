# Testing Architecture — HexaBlock Suite (Flutter/Dart)

This architecture applies to tests for the HexaBlock Suite game client. The current focus is the game core: the generic engine, the four variants, and the application use cases. Tests serve as living documentation of the rules a player or caller can observe. [Project brief, §3.6](references/Enunciado_ProyectoSemestral_HexaBlockSuite_v1.0_2026-10-23.html) · [Official class diagram](<Solución HexaSuite.drawio>)

## 0. Required rules

1. **Cover each public behavior.** Every domain function, entity, value object, aggregate, domain service, application service, and use case must have coverage for its observable behavior. Cover private helpers through the public operations that exercise them. Include valid inputs, meaningful boundaries, and rejected operations where applicable.
2. **Follow Arrange, Act, Assert (AAA).** Express those steps in each test as **Given / When / Then**. Give each test one action and a coherent observable outcome.
3. **Name tests in English.** Use `should_[expected_result]_when_[condition]`.
4. **Use the three levels in §2.** Keep domain construction, raw doubles, and infrastructure setup in the support code. A `test(...)` body reads as a game rule or a use case.
5. **Prefer state and results.** Assert occupied or empty cells, piece placement, tray contents, scores, public events, returned errors, or the result exposed by a use case. Verify a call only when the call itself is an observable part of the contract, such as publishing an audit event to an external service.
6. **Keep tests stable across refactors.** Write assertions against the public contract. If changing a constructor or replacing a mocking library forces business scenarios to be rewritten, move that dependency into the relevant support layer.

## 1. The four pillars of a good unit test

| Pillar | What it means for HexaBlock Suite |
|---|---|
| **Protection against regressions** | A test detects a broken rule the player cares about, such as a Fit level ending before all target cells are covered. |
| **Resistance to refactoring** | The scenario survives a change to the board representation, the order of internal operations, or the implementation of a strategy when the public behavior is equivalent. |
| **Fast feedback** | A unit test runs in process with a small board, controlled randomness, and in-memory dependencies. |
| **Maintainability** | The scenario names the rule, the action, and the outcome. Shared setup lives in Object Mothers and Testing APIs, and failures identify the rule that broke. |

## 2. Three-level testing architecture

| Level | Responsibility | HexaBlock Suite example |
|---|---|---|
| **Top — Test** | Specifies the scenario in domain language through Given / When / Then. | Given a line with one empty cell, when the player places a piece in the gap, then the line is cleared. |
| **Middle — Testing API (Builder)** | Sets up the system under test, configures doubles, invokes the public entry point, and checks the result. Chain `given...` and `when...` methods by returning `this`. For asynchronous actions, await the operation before asserting. | `PlaceLinesPieceTestApi` drives `GameRules` with the Lines strategies and checks the resulting board or move error. |
| **Bottom — Object Mother** | Provides valid, consistent domain fixtures through named factory methods. Creates fresh boards, pieces, contexts, and commands for each scenario. | `LinesContextMother` assembles a legal tray and context. `BoardMother` supplies the board and its cells. |

When a constructor changes, update the corresponding Mother. When the public test entry point or the double setup changes, update the Testing API. The test continues to describe the same behavior.

## 3. Dart and Flutter tools

- **Runner and assertions.** Use `flutter_test`, the project's direct test dependency, with `group(...)`, `test(...)`, and `expect(...)`. Use `testWidgets(...)` for widget tests when the UI scope opens. `package:test` is an option for pure Dart suites that declare it as a direct development dependency.
- **Repositories and ports.** Use hand-written in-memory fakes for ports such as `ILevelRepository` and `IProgressRepository`. Check a returned level or the progress available through the fake's public API. Keep fakes and their data fresh for each test.
- **Randomness and generated data.** Use an explicit seed when reproducibility is part of the behavior. Use a fixed sequence from a fake piece source to test the turn that consumes it. Board generation and later piece draws have separate sources in the design.
- **Mocks.** When an outbound call is part of the behavior, keep the double and its verification inside the Testing API. `mocktail` is a code-generation-free option when the team adds it as a direct development dependency. An in-memory fake remains the default for a repository with a state contract.
- **Local runs and CI.** Run the suite with `flutter test`, or target a test file with `flutter test <path>`. CI checks Dart formatting and analysis and runs `flutter test --coverage`. [CI workflow](../.github/workflows/ci.yml)

## 4. Test file layout

```text
test/
  _support/
    mothers/        # BoardMother, LinesContextMother, LevelMother
    apis/           # PlaceLinesPieceTestApi, StartLevelTestApi
    fakes/          # FakeLevelRepository, FakeProgressRepository, FixedPieceSource
  domain/           # Mirrors the organization of lib/domain
  application/      # Organizes tests by use case or application service
```

Use `*_test.dart` for test files. Group related scenarios under the public behavior they specify. Create support directories as the game-core tests need them.

## 5. Example — placing a piece in Hexa Lines

The Dart templates below follow the official UML. Use the implemented Dart signatures for domain constructors, `Either` handling, and reading board state. In this example, `linesContext`, `oneCellLinesPiece`, `linesRules`, and `boardValueAt` stand for fixture construction, production rules wiring, and public board reads that the Testing API or Mothers will supply.

**Object Mothers**

The first axis of this radius-one board includes the cells `(-1, 0)`, `(0, 0)`, and `(1, 0)`. The outer cells are occupied, and the center is empty. The remaining board cells start empty. The tray holds a one-cell piece with ID `7` and two other legal pieces, so placing that piece leaves pieces in the tray.

```dart
// test/_support/mothers/board_mother.dart
class BoardMother {
  static IBoard<Color> linesBoardWithOneCellGap() =>
      BoardBuilder<Color>(geometry: HexGeometry())
          .withRadius(HexCoord(0, 0), 1)
          .setInitialValue(HexCoord(-1, 0), Color.red)
          .setInitialValue(HexCoord(1, 0), Color.blue)
          .build();
}

// test/_support/mothers/lines_context_mother.dart
class LinesContextMother {
  static const playablePieceId = 7;

  static LinesContext withOneCellGapInALine() => linesContext(
    board: BoardMother.linesBoardWithOneCellGap(),
    tray: [
      oneCellLinesPiece(id: playablePieceId),
      oneCellLinesPiece(id: 8),
      oneCellLinesPiece(id: 9),
    ],
  );
}
```

**Testing API (Builder)**

The API drives the full rules for a Lines turn through `GameRules.applyMovement`. The successful case reads the resulting `LinesContext`. The rejected case reads the error result and checks that the occupied cell was preserved.

```dart
// test/_support/apis/place_lines_piece_test_api.dart
class PlaceLinesPieceTestApi {
  late LinesContext _initial;
  late GameRules<Color, LinesContext, PlacePiece> _rules;
  late Either<Error, LinesContext> _result;

  PlaceLinesPieceTestApi givenALineWithOneEmptyCell() {
    _initial = LinesContextMother.withOneCellGapInALine();
    _rules = linesRules();
    return this;
  }

  PlaceLinesPieceTestApi whenAPieceIsPlacedInTheGap() =>
      _placePieceAt(HexCoord(0, 0));

  PlaceLinesPieceTestApi whenAPieceIsPlacedOnAnOccupiedCell() =>
      _placePieceAt(HexCoord(1, 0));

  PlaceLinesPieceTestApi _placePieceAt(Coordinate anchor) {
    _result = _rules.applyMovement(
      _initial,
      PlacePiece(pieceId: LinesContextMother.playablePieceId, anchor: anchor),
    );
    return this;
  }

  void thenTheCompletedLineShouldBeCleared() {
    final context = _result.fold<LinesContext>(
      (error) => fail('Expected a valid placement, got $error'),
      (context) => context,
    );

    for (final cell in [HexCoord(-1, 0), HexCoord(0, 0), HexCoord(1, 0)]) {
      expect(boardValueAt(context, cell), isNull, reason: 'Cell $cell');
    }
  }

  void thenThePlacementShouldBeRejectedAndTheCellPreserved() {
    _result.fold(
      (_) => expect(boardValueAt(_initial, HexCoord(1, 0)), Color.blue),
      (_) => fail('Expected placement on an occupied cell to fail'),
    );
  }
}
```

**Test**

```dart
// test/domain/lines/place_lines_piece_test.dart
import 'package:flutter_test/flutter_test.dart';

import '../../_support/apis/place_lines_piece_test_api.dart';

void main() {
  group('Hexa Lines piece placement', () {
    test('should_clear_line_when_piece_fills_last_empty_cell', () {
      PlaceLinesPieceTestApi()
          .givenALineWithOneEmptyCell()
          .whenAPieceIsPlacedInTheGap()
          .thenTheCompletedLineShouldBeCleared();
    });

    test('should_reject_placement_when_target_cell_is_occupied', () {
      PlaceLinesPieceTestApi()
          .givenALineWithOneEmptyCell()
          .whenAPieceIsPlacedOnAnOccupiedCell()
          .thenThePlacementShouldBeRejectedAndTheCellPreserved();
    });
  });
}
```

**Interaction at a boundary**

For `StartLevelUseCase`, load a known level through `FakeLevelRepository` and assert the returned `StartGameDto` through the Testing API. If a future authorization decorator is required to publish denied starts to an external audit service, the outgoing audit event is itself observable. With `mocktail` declared, the Testing API can use the following illustrative assertion. The audit port and event are examples of that contract.

```dart
class _MockAuditSink extends Mock implements IAuditSink {}

// Inside an assertion method on the Testing API.
final deniedStart = isA<StartDenied>().having((event) => event.levelId, 'levelId', id);
verify(() => auditSink.publish(any(that: deniedStart))).called(1);
```

Register a fallback value in the Testing API setup if `any()` is used with a non-primitive parameter type.

### Coverage for the engine and each variant

| Scope | Behavior to cover |
|---|---|
| Generic engine | Instantiate `GameEngine` with a test-only cell value, context, and minimal rule strategies independent of the four variant factories. Exercise a valid and a rejected move and the outcome transitions exposed by the engine. |
| Hexa Lines | Place a piece, clear completed lines on each axis, and cover a move completing all three axes. Exercise occupied and out-of-bounds placements and tray refill after its last piece is used. |
| Hexa Fit | Place, rotate, and remove pieces. Verify victory on exact coverage and a still-active game while any target cell remains uncovered. |
| Hexa Sort | Place a stack, exercise a transfer cascade between adjacent stacks, and verify the resulting stacks and progress toward the level objective. |
| Hexa Merge | Slide one tile. Cover equal-value collision, at most one fusion per move, and a rejected slide that changes nothing. Test tile spawning and scoring at their respective boundaries. |
| Application use cases | Check that `StartRunUseCase` starts free play for Lines or Merge and `StartLevelUseCase` loads and starts a Fit or Sort level. Cover invalid inputs and authorization where the use case contract specifies them. |

## 6. Review checklist

- [ ] Does the test read as a game rule or use case with Given / When / Then?
- [ ] Does an Object Mother create the domain data, with fresh fixtures for each case?
- [ ] Does the Testing API own double configuration, the public entry point, and assertions?
- [ ] Does the test check a public result, state, or event, with interaction verification reserved for an observable boundary contract?
- [ ] Does the name follow `should_[expected_result]_when_[condition]`?
- [ ] Does the suite cover the public behavior of the affected function, entity, value object, aggregate, service, or use case?
- [ ] Are generated inputs repeatable, and does the generic engine suite use a cell type independent of production variants?

## 7. References

- Vladimir Khorikov, *Unit Testing Principles, Practices, and Patterns*, chapters 2–5 on isolation, AAA, the four pillars, and mock fragility. [Manning](https://www.manning.com/books/unit-testing)
- Robert C. Martin, *Clean Architecture*, chapter 28, “The Test Boundary.” [Chapter 28](https://www.oreilly.com/library/view/clean-architecture-a/9780134494272/ch28.xhtml)
- HexaBlock Suite semester project brief, §3.6, and the team's current game-core design. [Project brief](references/Enunciado_ProyectoSemestral_HexaBlockSuite_v1.0_2026-10-23.html) · [Official class diagram](<Solución HexaSuite.drawio>)

## 8. Credits

This document is an **ADAPTATION** for HexaBlock Suite of the testing architecture presented by Group 5 in the Arrow Maze Flutter project. Credit for the original guide and its three-level testing structure goes to the Group 5 contributors. [Original repository — ACifuentesH/ucab-arrowmaze-mobile](https://github.com/ACifuentesH/ucab-arrowmaze-mobile)
