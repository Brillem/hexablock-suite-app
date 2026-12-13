import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/game/game_outcome.dart';
import 'package:hexablock_suite/domain/variants/merge/merge_config.dart';

import '../../../_support/apis/merge_engine_test_api.dart';
import '../../../_support/mothers/merge_mother.dart';

void main() {
  group('Hexa Merge goal and endless play', () {
    test('should_set_256_as_the_goal_tile_when_no_goal_is_chosen', () {
      // Given / When
      const goal = MergeConfig.defaultTargetValue;

      // Then
      expect(goal, 256);
    });

    test('should_keep_playing_and_report_the_goal_when_a_merge_reaches_it', () {
      // Given
      final api = MergeEngineTestApi().givenABoard(MergeMother.twoPairsOf128());

      // When
      api.whenSlidingRight(MergeMother.firstPair.$1);

      // Then
      api
        ..thenTheGameIs(GameOutcome.playing)
        ..thenTurnReportsTheGoal(0, value: 256)
        ..thenTheGoalIsMarkedReached(true)
        ..thenTheBestTileIs(256);
    });

    test('should_report_the_goal_once_when_another_goal_tile_is_made', () {
      // Given
      final api = MergeEngineTestApi().givenABoard(MergeMother.twoPairsOf128());

      // When
      api
        ..whenSlidingRight(MergeMother.firstPair.$1)
        ..whenSlidingRight(MergeMother.secondPair.$1);

      // Then
      api
        ..thenTurnReportsTheGoal(0, value: 256)
        ..thenTurnReportsNoGoal(1)
        ..thenTheGameIs(GameOutcome.playing);
    });

    test('should_not_report_the_goal_when_a_merge_stays_below_it', () {
      // Given
      final api = MergeEngineTestApi().givenABoard(
        MergeMother.twoPairsOf128(),
        targetValue: 512,
      );

      // When
      api.whenSlidingRight(MergeMother.firstPair.$1);

      // Then
      api
        ..thenTurnReportsNoGoal(0)
        ..thenTheGoalIsMarkedReached(false);
    });

    test('should_forget_the_goal_when_the_move_that_reached_it_is_undone', () {
      // Given
      final api = MergeEngineTestApi().givenABoard(MergeMother.twoPairsOf128());

      // When
      api
        ..whenSlidingRight(MergeMother.firstPair.$1)
        ..whenTheLastMoveIsUndone();

      // Then
      api
        ..thenTheGoalIsMarkedReached(false)
        ..thenTheBestTileIs(128);
    });

    test('should_win_when_the_board_locks_after_the_goal_was_reached', () {
      // Given
      final api = MergeEngineTestApi().givenABoard(
        MergeMother.lockedBoard(),
        goalReached: true,
      );

      // Then
      api.thenTheEndGameOutcomeIs(GameOutcome.victory);
    });

    test('should_lose_when_the_board_locks_before_the_goal_was_reached', () {
      // Given
      final api = MergeEngineTestApi().givenABoard(MergeMother.lockedBoard());

      // Then
      api.thenTheEndGameOutcomeIs(GameOutcome.defeat);
    });

    test('should_store_the_best_tile_with_the_score_when_the_run_ends', () {
      // Given
      final api = MergeEngineTestApi().givenABoard(MergeMother.twoPairsOf128());

      // When
      api.whenSlidingRight(MergeMother.firstPair.$1);

      // Then
      api.thenTheEndResultKeepsTheBestTile(256);
    });
  });
}
