import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../_support/apis/hexa_suite_test_api.dart';
import '../_support/mothers/level_file_mother.dart';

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

    test('should_reject_the_previous_handler_when_fit_restarts', () async {
      // Given
      final api = await HexaSuiteTestApi().givenTheFitLevelWasRestarted();

      // When
      await api.whenThePreviousFitHandlerPlacesAPiece();

      // Then
      api.thenTheMoveIsRejectedWith('No game in progress');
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

    test('should_move_a_placed_fit_piece_in_one_move_when_it_slides_over_its_own_cells', () async {
      // Given
      final api = await HexaSuiteTestApi()
          .givenTheFitTwoDominoLevelInProgress();
      await api.whenTheFirstDominoIsPlacedAtTheStart();

      // When
      await api.whenThePlacedDominoIsMovedBy('1,0');

      // Then
      api.thenThePieceCoversAfterMoves(1, {'1,0', '2,0'}, 2);
    });

    test('should_reject_moving_a_placed_fit_piece_and_keep_the_board_when_it_leaves_the_figure', () async {
      // Given
      final api = await HexaSuiteTestApi()
          .givenTheFitTwoDominoLevelInProgress();
      await api.whenTheFirstDominoIsPlacedAtTheStart();

      // When
      await api.whenThePlacedDominoIsMovedBy('3,0');

      // Then
      api
        ..thenTheMoveIsRejectedWith('Invalid move')
        ..thenTheBoardIsUnchanged();
    });

    test('should_reject_moving_a_placed_fit_piece_onto_another_piece_and_keep_the_board', () async {
      // Given
      final api = await HexaSuiteTestApi().givenTheFitOpenRowLevelInProgress();
      await api.whenTheFirstDominoIsPlacedAtTheStart();
      await api.whenTheSecondDominoIsPlacedAtTheEnd();

      // When
      await api.whenThePlacedDominoIsMovedBy('1,0');

      // Then
      api
        ..thenTheMoveIsRejectedWith('Invalid move')
        ..thenTheBoardIsUnchanged();
    });

    test('should_reject_moving_a_placed_fit_piece_by_no_offset_and_keep_the_move_count', () async {
      // Given
      final api = await HexaSuiteTestApi()
          .givenTheFitTwoDominoLevelInProgress();
      await api.whenTheFirstDominoIsPlacedAtTheStart();

      // When
      await api.whenThePlacedDominoIsMovedBy('0,0');

      // Then
      api
        ..thenTheMoveIsRejectedWith('Invalid move')
        ..thenTheBoardIsUnchanged();
    });

    test('should_keep_the_lower_colors_of_a_stack_when_its_top_run_completes_another', () async {
      // Given
      final api = await HexaSuiteTestApi().whenLevelStarts(
        HexaModes.hexaSort,
        LevelFileMother.sortSplitRunLevelId,
      );

      // When
      await api.whenTheFirstTrayPieceIsPlacedAt(LevelFileMother.sortFarCell);

      // Then
      api
        ..thenAfterTheMoveCellHoldsAStackOf(
          LevelFileMother.sortMixedStackCell,
          ['blue'],
        )
        ..thenAfterTheMoveCellIsEmpty(LevelFileMother.sortRedStackCell);
    });

    test(
      'should_report_each_stack_transfer_before_the_completion_it_causes',
      () async {
        // Given
        final api = await HexaSuiteTestApi().whenLevelStarts(
          HexaModes.hexaSort,
          LevelFileMother.sortSplitRunLevelId,
        );

        // When
        await api.whenTheFirstTrayPieceIsPlacedAt(LevelFileMother.sortFarCell);

        // Then
        api.thenTheMoveReportsATransferThatCompletesAStack(
          from: LevelFileMother.sortMixedStackCell,
          to: LevelFileMother.sortRedStackCell,
          color: 'red',
          amount: 4,
        );
      },
    );

    test('should_report_the_placed_piece_when_a_fit_piece_is_placed', () async {
      // Given
      final api = await HexaSuiteTestApi().givenTheFitDominoLevelInProgress();

      // When
      await api.whenTheDominoIsPlacedAfterSeconds(5);

      // Then
      api.thenTheTurnReportsAPlacedPieceOf(2);
    });

    test(
      'should_report_the_slide_from_its_origin_when_a_merge_tile_slides',
      () async {
        // Given
        final api = await HexaSuiteTestApi().givenAMergeGameInProgress();

        // When
        await api.whenATileSlides();

        // Then
        api.thenTheTurnReportsTheSlideFromItsOrigin();
      },
    );
  });
}
