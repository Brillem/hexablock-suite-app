import 'package:flutter_test/flutter_test.dart';

import '../_support/apis/hexa_suite_test_api.dart';

void main() {
  group('ApplyMoveUseCase', () {
    test('should_not_spawn_a_merge_tile_after_the_first_slide', () async {
      // Given
      final api = await HexaSuiteTestApi().givenAMergeGameInProgress();

      // When
      await api.whenATileSlides();

      // Then
      api.thenTheMergeBoardHoldsTilesAfterMoves(2, 1);
    });

    test('should_spawn_a_merge_tile_after_every_second_slide', () async {
      // Given
      final api = await HexaSuiteTestApi().givenAMergeGameInProgress();
      await api.whenATileSlides();

      // When
      await api.whenATileSlides();

      // Then
      api.thenTheMergeBoardHoldsTilesAfterMoves(3, 2);
    });

    test('should_reject_the_move_when_no_game_is_in_progress', () async {
      // Given / When
      final api = await HexaSuiteTestApi().whenAMoveIsSentWithoutAGame();

      // Then
      api.thenTheMoveIsRejectedWith('No game in progress');
    });

    test(
      'should_place_the_piece_and_refresh_the_tray_when_a_lines_piece_fits',
      () async {
        // Given
        final api = await HexaSuiteTestApi().givenALinesGameInProgress();

        // When
        await api.whenTheFirstTrayPieceIsPlacedAt('0,0');

        // Then
        api.thenTheTrayOffers(2);
      },
    );

    test(
      'should_report_the_placed_piece_when_a_lines_piece_is_placed',
      () async {
        // Given
        final api = await HexaSuiteTestApi().givenALinesGameInProgress();
        final cells = api.firstTrayPieceSize;

        // When
        await api.whenTheFirstTrayPieceIsPlacedAt('0,0');

        // Then
        api.thenTheTurnReportsAPlacedPieceOf(cells);
      },
    );

    test(
      'should_reject_the_placement_and_keep_the_board_when_a_cell_is_occupied',
      () async {
        // Given
        final api = await HexaSuiteTestApi().givenALinesGameInProgress();
        await api.givenAFirstPiecePlacedInTheCenter();

        // When
        await api.whenTheFirstTrayPieceIsPlacedAt('0,0');

        // Then
        api
          ..thenTheMoveIsRejectedWith('Invalid move')
          ..thenTheBoardIsUnchanged();
      },
    );

    test('should_win_the_fit_level_with_full_score_when_the_figure_is_covered_quickly', () async {
      // Given
      final api = await HexaSuiteTestApi().givenTheFitDominoLevelInProgress();

      // When
      await api.whenTheDominoIsPlacedAfterSeconds(5);

      // Then
      api
        ..thenTheMoveIsAcceptedCoveringCells(2)
        ..thenTheLevelIsWonWithScore(100);
    });
  });
}
