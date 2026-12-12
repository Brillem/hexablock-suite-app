import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../_support/apis/hexa_suite_test_api.dart';
import '../_support/mothers/level_file_mother.dart';

void main() {
  group('ResumeGameUseCase', () {
    test(
      'should_resume_a_lines_game_exactly_where_the_app_was_closed',
      () async {
        // Given
        final api = await HexaSuiteTestApi().givenALinesGameInProgress();
        await api.whenTheFirstTrayPieceIsPlacedAt('0,0');
        await api.whenTheAppRestarts();

        // When
        await api.whenTheSavedGameIsResumed(HexaModes.hexaLine);

        // Then
        api
          ..thenTheResumedGameIs(HexaModes.hexaLine)
          ..thenTheResumedGameMatchesTheGameBeforeRestart();
      },
    );

    test(
      'should_resume_a_merge_game_exactly_where_the_app_was_closed',
      () async {
        // Given
        final api = await HexaSuiteTestApi().givenAMergeGameInProgress();
        await api.whenATileSlides();
        await api.whenTheAppRestarts();

        // When
        await api.whenTheSavedGameIsResumed(HexaModes.hexaMerge);

        // Then
        api
          ..thenTheResumedGameIs(HexaModes.hexaMerge)
          ..thenTheResumedGameMatchesTheGameBeforeRestart();
      },
    );

    test(
      'should_resume_a_sort_level_exactly_where_the_app_was_closed',
      () async {
        // Given
        final api = await HexaSuiteTestApi().whenLevelStarts(
          HexaModes.hexaSort,
          LevelFileMother.sortStarterLevelId,
        );
        await api.whenTheFirstTrayPieceIsPlacedAt(LevelFileMother.sortFarCell);
        await api.whenTheAppRestarts();

        // When
        await api.whenTheSavedGameIsResumed(HexaModes.hexaSort);

        // Then
        api
          ..thenTheResumedGameIs(
            HexaModes.hexaSort,
            levelId: LevelFileMother.sortStarterLevelId,
          )
          ..thenTheResumedGameMatchesTheGameBeforeRestart();
      },
    );

    test('should_resume_a_fit_level_with_its_clock_continuing_from_the_saved_seconds', () async {
      // Given
      final api = await HexaSuiteTestApi()
          .givenTheFitTwoDominoLevelInProgress();
      api.givenTheClockShowsSeconds(20);
      await api.whenTheFirstDominoIsPlacedAtTheStart();
      await api.whenTheAppRestarts();

      // When
      await api.whenTheSavedGameIsResumed(HexaModes.hexaFit);
      await api.whenTheSecondDominoIsPlacedAfterSeconds(5);
      await api.whenProgressIsLoaded(HexaModes.hexaFit);

      // Then
      api
        ..thenTheResumedGameMatchesTheGameBeforeRestart()
        ..thenTheResumedClockShows(20)
        ..thenTheStoredProgressIsAFitRating(
          2,
          levelId: LevelFileMother.fitTwoDominoLevelId,
        );
    });

    test('should_keep_the_fit_clock_saved_at_the_last_checkpoint', () async {
      // Given
      final api = await HexaSuiteTestApi()
          .givenTheFitTwoDominoLevelInProgress();
      api.givenTheClockShowsSeconds(3);
      await api.whenTheFirstDominoIsPlacedAtTheStart();
      api.givenTheClockShowsSeconds(18);
      await api.whenTheGameIsCheckpointed();
      await api.whenTheAppRestarts();

      // When
      await api.whenTheSavedGameIsResumed(HexaModes.hexaFit);

      // Then
      api.thenTheResumedClockShows(18);
    });

    test('should_not_count_paused_seconds_on_the_fit_clock', () async {
      // Given
      final api = await HexaSuiteTestApi()
          .givenTheFitTwoDominoLevelInProgress();
      api.givenTheClockShowsSeconds(3);
      await api.whenTheFirstDominoIsPlacedAtTheStart();
      api.whenTheGameIsPaused();
      api.givenTheClockShowsSeconds(18);
      api.whenTheGameIsUnpaused();
      api.givenTheClockShowsSeconds(20);
      await api.whenTheGameIsCheckpointed();
      await api.whenTheAppRestarts();

      // When
      await api.whenTheSavedGameIsResumed(HexaModes.hexaFit);

      // Then
      api.thenTheResumedClockShows(5);
    });

    test(
      'should_save_the_seconds_reached_before_the_pause_while_paused',
      () async {
        // Given
        final api = await HexaSuiteTestApi()
            .givenTheFitTwoDominoLevelInProgress();
        api.givenTheClockShowsSeconds(3);
        await api.whenTheFirstDominoIsPlacedAtTheStart();
        api.whenTheGameIsPaused();
        api.givenTheClockShowsSeconds(40);
        await api.whenTheGameIsCheckpointed();
        await api.whenTheAppRestarts();

        // When
        await api.whenTheSavedGameIsResumed(HexaModes.hexaFit);

        // Then
        api.thenTheResumedClockShows(3);
      },
    );

    test('should_pause_the_shared_clock_immediately_when_the_pause_command_is_issued', () async {
      // Given
      final api = await HexaSuiteTestApi()
          .givenTheFitTwoDominoLevelInProgress();
      api.givenTheClockShowsSeconds(3);
      await api.whenTheFirstDominoIsPlacedAtTheStart();

      // When
      final pause = api.whenThePauseCommandIsIssued();
      api.givenTheClockShowsSeconds(18);
      await pause;
      api.whenTheGameIsUnpaused();
      api.givenTheClockShowsSeconds(20);
      await api.whenTheGameIsCheckpointed();
      await api.whenTheAppRestarts();
      await api.whenTheSavedGameIsResumed(HexaModes.hexaFit);

      // Then
      api.thenTheResumedClockShows(5);
    });

    test('should_keep_the_saved_game_when_a_level_is_described', () async {
      // Given
      final api = await HexaSuiteTestApi()
          .givenTheFitTwoDominoLevelInProgress();
      await api.whenTheFirstDominoIsPlacedAtTheStart();

      // When
      await api.whenLevelIsDescribed(
        HexaModes.hexaFit,
        LevelFileMother.fitDominoLevelId,
      );
      await api.whenTheSavedGameIsCheckedFor(HexaModes.hexaFit);

      // Then
      api
        ..thenTheDescribedLevelHasPieces(1)
        ..thenThereIsASavedGame();
    });

    test('should_resume_an_undone_move_that_can_still_be_redone', () async {
      // Given
      final api = await HexaSuiteTestApi()
          .givenTheFitTwoDominoLevelInProgress();
      await api.whenTheFirstDominoIsPlacedAtTheStart();
      await api.whenThePlayerUndoes();
      await api.whenTheAppRestarts();

      // When
      await api.whenTheSavedGameIsResumed(HexaModes.hexaFit);
      await api.whenThePlayerRedoes();

      // Then
      api.thenTheMoveIsAcceptedCoveringCells(2);
    });

    test('should_keep_a_saved_game_per_mode', () async {
      // Given
      final api = await HexaSuiteTestApi().givenALinesGameInProgress();
      await api.whenTheFirstTrayPieceIsPlacedAt('0,0');
      await api.givenAMergeGameInProgress();
      await api.whenATileSlides();
      await api.whenTheAppRestarts();

      // When
      await api.whenTheSavedGameIsCheckedFor(HexaModes.hexaLine);

      // Then
      api.thenThereIsASavedGame();
      await api.whenTheSavedGameIsCheckedFor(HexaModes.hexaMerge);
      api.thenThereIsASavedGame();
    });

    test('should_forget_the_saved_game_once_it_is_finished', () async {
      // Given
      final api = await HexaSuiteTestApi().givenTheFitDominoLevelInProgress();
      await api.whenTheDominoIsPlacedAfterSeconds(5);
      await api.whenTheAppRestarts();

      // When
      await api.whenTheSavedGameIsCheckedFor(HexaModes.hexaFit);

      // Then
      api.thenThereIsNoSavedGame();
    });

    test('should_not_save_a_finished_game_again_on_a_checkpoint', () async {
      // Given
      final api = await HexaSuiteTestApi().givenTheFitDominoLevelInProgress();
      await api.whenTheDominoIsPlacedAfterSeconds(5);
      await api.whenTheGameIsCheckpointed();
      await api.whenTheAppRestarts();

      // When
      await api.whenTheSavedGameIsCheckedFor(HexaModes.hexaFit);

      // Then
      api.thenThereIsNoSavedGame();
    });

    test('should_resume_nothing_when_no_game_was_left_in_progress', () async {
      // Given
      final api = HexaSuiteTestApi();

      // When
      await api.whenTheSavedGameIsResumed(HexaModes.hexaLine);
      await api.whenTheSavedGameIsCheckedFor(HexaModes.hexaLine);

      // Then
      api
        ..thenNothingIsResumed()
        ..thenThereIsNoSavedGame();
    });

    test(
      'should_discard_a_saved_game_that_can_no_longer_be_replayed',
      () async {
        // Given
        final api = await HexaSuiteTestApi()
            .givenASavedLinesGameThatCannotBeReplayed();

        // When
        await api.whenTheSavedGameIsResumed(HexaModes.hexaLine);
        await api.whenTheSavedGameIsCheckedFor(HexaModes.hexaLine);

        // Then
        api
          ..thenNothingIsResumed()
          ..thenThereIsNoSavedGame();
      },
    );

    test(
      'should_not_record_moves_into_the_previous_game_after_a_failed_resume',
      () async {
        // Given
        final api = await HexaSuiteTestApi().givenALinesGameInProgress();
        await api.whenTheFirstTrayPieceIsPlacedAt('0,0');
        await api.givenASavedFitGameThatBreaksAfterItsFirstMove();
        await api.whenTheSavedGameIsResumed(HexaModes.hexaFit);

        // When
        await api.whenTheSecondDominoIsPlacedAtTheEnd();
        await api.whenTheSavedGameIsCheckedFor(HexaModes.hexaLine);

        // Then
        api
          ..thenNothingIsResumed()
          ..thenThereIsASavedGame();
      },
    );

    test('should_keep_playing_when_the_game_cannot_be_saved', () async {
      // Given
      final api = await HexaSuiteTestApi()
          .givenTheDeviceCannotSaveGames()
          .givenTheFitTwoDominoLevelInProgress();

      // When
      await api.whenTheFirstDominoIsPlacedAtTheStart();
      await api.whenThePlayerUndoes();
      await api.whenThePlayerRedoes();
      await api.whenTheSavedGameIsResumed(HexaModes.hexaFit);
      await api.whenTheSavedGameIsCheckedFor(HexaModes.hexaFit);

      // Then
      api
        ..thenTheMoveIsAcceptedCoveringCells(2)
        ..thenNothingIsResumed()
        ..thenThereIsNoSavedGame();
    });
  });
}
