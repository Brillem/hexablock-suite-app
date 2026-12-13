import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../_support/apis/hexa_suite_test_api.dart';

void main() {
  group('StartRunUseCase', () {
    test('should_start_lines_on_an_empty_61_cell_board_with_three_pieces_when_free_play_starts', () async {
      // Given / When
      final api = await HexaSuiteTestApi().whenFreePlayStarts(
        HexaModes.hexaLine,
      );

      // Then
      api
        ..thenTheBoardHasCellsAndFilledCells(61, 0)
        ..thenTheTrayOffers(3)
        ..thenTheGameIsPlayingWithScore(0);
    });

    test('should_start_merge_with_two_tiles_on_a_19_cell_board_when_free_play_starts', () async {
      // Given / When
      final api = await HexaSuiteTestApi().whenFreePlayStarts(
        HexaModes.hexaMerge,
      );

      // Then
      api
        ..thenTheBoardHasCellsAndFilledCells(19, 2)
        ..thenTheGameIsPlayingWithScore(0);
    });

    test('should_start_merge_with_the_256_goal_not_yet_reached_when_no_goal_is_chosen', () async {
      // Given / When
      final api = await HexaSuiteTestApi().whenMergeStartsWithoutAGoal();

      // Then
      api.thenTheMergeGoalIs(256, reached: false);
    });

    test('should_reject_the_start_when_the_mode_is_played_by_levels', () async {
      // Given / When
      final api = await HexaSuiteTestApi().whenFreePlayStarts(
        HexaModes.hexaFit,
      );

      // Then
      api.thenTheStartIsRejected();
    });

    test(
      'should_reject_the_start_when_the_options_belong_to_another_mode',
      () async {
        // Given / When
        final api = await HexaSuiteTestApi().whenFreePlayStartsWithOptionsOf(
          HexaModes.hexaLine,
          HexaModes.hexaMerge,
        );

        // Then
        api.thenTheStartIsRejected();
      },
    );

    test('should_tell_the_screen_how_often_a_merge_tile_spawns', () async {
      // Given / When
      final api = await HexaSuiteTestApi().whenFreePlayStarts(
        HexaModes.hexaMerge,
      );

      // Then
      api.thenATileSpawnsEvery(2);
    });
  });
}
