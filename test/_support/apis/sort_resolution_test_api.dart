import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/cells/color.dart';
import 'package:hexablock_suite/domain/cells/stack.dart';
import 'package:hexablock_suite/domain/core/either.dart';
import 'package:hexablock_suite/domain/core/game_error.dart';
import 'package:hexablock_suite/domain/engine/game_engine.dart';
import 'package:hexablock_suite/domain/events/game_event.dart';
import 'package:hexablock_suite/domain/events/stack_completed.dart';
import 'package:hexablock_suite/domain/events/stack_transferred.dart';
import 'package:hexablock_suite/domain/game/turn_step_result.dart';
import 'package:hexablock_suite/domain/geometry/coordinate.dart';
import 'package:hexablock_suite/domain/moves/place_piece.dart';
import 'package:hexablock_suite/domain/progress/results.dart';
import 'package:hexablock_suite/domain/rules/drag_movement.dart';
import 'package:hexablock_suite/domain/rules/game_rules.dart';
import 'package:hexablock_suite/domain/variants/sort/sort_context.dart';
import 'package:hexablock_suite/domain/variants/sort/sort_resolution.dart';
import 'package:hexablock_suite/domain/variants/sort/sort_score_policy.dart';

import '../mothers/sort_mother.dart';

/// Testing API that drives Hexa Sort moves through [GameEngine] and inspects
/// the resulting board, goals and emitted domain events.
final class SortResolutionTestApi {
  late GameEngine<Stack, SortContext, SortResult, PlacePiece> _engine;
  late Either<GameError, TurnStepResult<SortContext>> _lastTurn;

  // --- GIVEN ---

  SortResolutionTestApi givenBoardAndTray({
    required Map<Coordinate, List<(Color, int)>> stacks,
    required List<(Color, int)> playablePiece,
    int goalsTarget = 5,
  }) {
    final context = SortMother.context(
      initialStacks: {
        for (final entry in stacks.entries)
          entry.key: SortMother.stackOf(entry.value),
      },
      tray: [
        SortMother.pieceOf(playablePiece, id: SortMother.playablePieceId),
        SortMother.pieceOf([(Color.purple, 2)], id: 2),
      ],
      goalsTarget: goalsTarget,
    );
    _engine = GameEngine<Stack, SortContext, SortResult, PlacePiece>(
      rules: GameRules<Stack, SortContext, PlacePiece>(
        movement: const DragMovement<Stack, SortContext>(),
        resolutionModel: SortResolution(
          geometry: SortMother.geometry,
          pieceSource: SortMother.refillSource(),
        ),
        scorePolicy: const SortScorePolicy(),
      ),
      initialContext: context,
    );
    return this;
  }

  // --- WHEN ---

  SortResolutionTestApi whenPlayableStackIsPlacedAt(Coordinate cell) {
    _lastTurn = _engine.applyMovement(
      PlacePiece(pieceId: SortMother.playablePieceId, anchor: cell),
    );
    return this;
  }

  // --- THEN ---

  TurnStepResult<SortContext> get _turn => _lastTurn.fold(
    (error) => fail('Expected valid move, got error: ${error.message}'),
    (turn) => turn,
  );

  List<GameEvent> get _sortEvents => _turn.events
      .where((e) => e is StackTransferred || e is StackCompleted)
      .toList();

  SortResolutionTestApi thenGoalsDoneIs(int expected) {
    expect(_turn.context.goalsDone, expected);
    return this;
  }

  SortResolutionTestApi thenCellIsEmpty(Coordinate cell) {
    expect(
      _turn.context.board.getValue(cell),
      isNull,
      reason: 'Expected cell $cell to be empty',
    );
    return this;
  }

  SortResolutionTestApi thenCellHolds(
    Coordinate cell,
    List<(Color, int)> runs,
  ) {
    final expected = [
      for (final (color, count) in runs) ...List.filled(count, color),
    ];
    final actual = _turn.context.board.getValue(cell);
    expect(actual, isNotNull, reason: 'Expected cell $cell to hold a stack');
    expect(actual!.colors, expected);
    return this;
  }

  SortResolutionTestApi thenSortEventsMatch(List<Object> expected) {
    final actual = _sortEvents;
    expect(
      actual,
      hasLength(expected.length),
      reason: 'Unexpected sort event count: $actual',
    );
    for (var i = 0; i < expected.length; i++) {
      final event = actual[i];
      final spec = expected[i];
      if (spec is StackTransferred) {
        expect(event, isA<StackTransferred>(), reason: 'Event #$i');
        final transfer = event as StackTransferred;
        expect(
          (transfer.from, transfer.to, transfer.color, transfer.amount),
          (spec.from, spec.to, spec.color, spec.amount),
          reason: 'Transfer event #$i mismatch',
        );
      } else if (spec is StackCompleted) {
        expect(event, isA<StackCompleted>(), reason: 'Event #$i');
        final completed = event as StackCompleted;
        expect(
          (completed.color, completed.at),
          (spec.color, spec.at),
          reason: 'Completion event #$i mismatch',
        );
      } else {
        fail('Unsupported event expectation: $spec');
      }
    }
    return this;
  }

  SortResolutionTestApi thenBoardHasNoAdjacentMatchingTopColors() {
    final board = _turn.context.board;
    for (final cell in board.getPositions()) {
      final stack = board.getValue(cell);
      if (stack == null || stack.isEmpty) continue;
      final neighbors = board.getNeighborhoodIterator(
        cell,
        SortMother.geometry,
      );
      while (neighbors.hasNext()) {
        final neighbor = neighbors.getNext();
        final other = board.getValue(neighbor);
        if (other == null || other.isEmpty) continue;
        expect(
          other.top,
          isNot(stack.top),
          reason: 'Unresolved adjacent match between $cell and $neighbor',
        );
      }
    }
    return this;
  }

  /// Snapshot of non-empty stacks for determinism comparisons.
  Map<Coordinate, List<Color>> occupiedStacks() {
    final board = _turn.context.board;
    return {
      for (final cell in board.getPositions())
        if (board.getValue(cell) case final stack?) cell: stack.colors,
    };
  }
}
