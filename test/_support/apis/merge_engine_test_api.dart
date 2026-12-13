import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/core/either.dart';
import 'package:hexablock_suite/domain/core/game_error.dart';
import 'package:hexablock_suite/domain/engine/game_engine.dart';
import 'package:hexablock_suite/domain/events/goal_reached.dart';
import 'package:hexablock_suite/domain/game/game_outcome.dart';
import 'package:hexablock_suite/domain/game/turn_step_result.dart';
import 'package:hexablock_suite/domain/geometry/hex_coord.dart';
import 'package:hexablock_suite/domain/moves/slide_tile.dart';
import 'package:hexablock_suite/domain/progress/progress_entry.dart';
import 'package:hexablock_suite/domain/progress/results.dart';
import 'package:hexablock_suite/domain/variants/merge/merge_config.dart';
import 'package:hexablock_suite/domain/variants/merge/merge_context.dart';
import 'package:hexablock_suite/domain/variants/merge/merge_factory.dart';

import '../mothers/merge_mother.dart';

/// Testing API that drives Hexa Merge turns through [GameEngine] from a
/// chosen board and inspects the outcome, the events and the end result.
final class MergeEngineTestApi {
  late GameEngine<int, MergeContext, ScoreResult, SlideTile> _engine;
  final _factory = MergeFactory(MergeMother.geometry);
  late MergeConfig _config;
  final _turns = <Either<GameError, TurnStepResult<MergeContext>>>[];

  // --- GIVEN ---

  MergeEngineTestApi givenABoard(
    Map<HexCoord, int> tiles, {
    int targetValue = MergeMother.goal,
    bool goalReached = false,
  }) {
    _config = MergeMother.config(targetValue: targetValue);
    _engine = GameEngine<int, MergeContext, ScoreResult, SlideTile>(
      rules: _factory.createRules(_config),
      initialContext: MergeContext(
        board: MergeMother.boardWith(tiles),
        targetValue: targetValue,
        goalReached: goalReached,
      ),
      history: _factory.createHistory(),
    );
    return this;
  }

  // --- WHEN ---

  MergeEngineTestApi whenSlidingRight(HexCoord origin) {
    _turns.add(
      _engine.applyMovement(
        SlideTile(origin: origin, direction: MergeMother.right.offset),
      ),
    );
    return this;
  }

  MergeEngineTestApi whenTheLastMoveIsUndone() {
    _engine.undo();
    return this;
  }

  // --- THEN ---

  TurnStepResult<MergeContext> _turn(int index) => _turns[index].fold(
    (error) => fail('Expected turn #$index to be valid: ${error.message}'),
    (turn) => turn,
  );

  MergeEngineTestApi thenTheGameIs(GameOutcome expected) {
    expect(_engine.outcome, expected);
    return this;
  }

  MergeEngineTestApi thenTurnReportsTheGoal(int index, {required int value}) {
    final goals = _turn(index).events.whereType<GoalReached>().toList();
    expect(goals, hasLength(1), reason: 'Turn #$index should reach the goal');
    expect(goals.single.value, value);
    return this;
  }

  MergeEngineTestApi thenTurnReportsNoGoal(int index) {
    expect(_turn(index).events.whereType<GoalReached>(), isEmpty);
    return this;
  }

  MergeEngineTestApi thenTheGoalIsMarkedReached(bool expected) {
    expect(_engine.currentContext.goalReached, expected);
    return this;
  }

  MergeEngineTestApi thenTheBestTileIs(int expected) {
    expect(_engine.currentContext.bestTile, expected);
    return this;
  }

  MergeEngineTestApi thenTheEndGameOutcomeIs(GameOutcome expected) {
    expect(
      _factory.createRules(_config).checkEndGame(_engine.currentContext),
      expected,
    );
    return this;
  }

  MergeEngineTestApi thenTheEndResultKeepsTheBestTile(int expected) {
    final result = _engine.currentContext
        .getEndGameResult(GameOutcome.defeat)
        .fold((error) => fail(error.message), (result) => result);
    expect(result.bestTile, expected);
    final entry = _factory.createProgressModel().translate(result);
    expect(entry, isA<ScoreEntry>());
    final score = entry! as ScoreEntry;
    expect(score.bestTile, expected);
    expect(score.points, result.finalScore);
    return this;
  }
}
