import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../_support/apis/hexa_suite_test_api.dart';
import '../_support/mothers/level_file_mother.dart';

void main() {
  group('StartLevelUseCase', () {
    test(
      'should_start_the_fit_level_with_its_figure_and_every_piece_available',
      () async {
        // Given / When
        final api = await HexaSuiteTestApi().whenLevelStarts(
          HexaModes.hexaFit,
          LevelFileMother.fitDominoLevelId,
        );

        // Then
        api
          ..thenTheLevelStartsAs(
            HexaModes.hexaFit,
            LevelFileMother.fitDominoLevelId,
          )
          ..thenTheBoardHasCellsAndFilledCells(2, 0)
          ..thenTheTrayOffers(1);
      },
    );

    test(
      'should_start_the_sort_level_with_its_initial_stack_and_a_full_tray',
      () async {
        // Given / When
        final api = await HexaSuiteTestApi().whenLevelStarts(
          HexaModes.hexaSort,
          LevelFileMother.sortStarterLevelId,
        );

        // Then
        api
          ..thenTheBoardHasCellsAndFilledCells(19, 1)
          ..thenCellHoldsAStackOf(LevelFileMother.sortInitialStackCell, [
            'red',
            'red',
            'red',
          ])
          ..thenTheTrayOffers(3);
      },
    );

    for (final mode in [HexaModes.hexaSort, HexaModes.hexaFit]) {
      test(
        'should_preserve_the_active_game_when_${mode.name}_opens_in_the_other_launcher',
        () async {
          // Given
          final api = await HexaSuiteTestApi()
              .givenTheFitDominoWithItsPlaceHandler();

          // When
          await api.whenALevelIsOpenedInTheOtherLauncher(mode);

          // Then
          await api
              .thenTheWrongInputIsRejectedAndTheOriginalFitHandlerStillWorks();
        },
      );
    }

    test('should_reject_the_start_when_the_mode_is_free_play', () async {
      // Given / When
      final api = await HexaSuiteTestApi().whenLevelStarts(
        HexaModes.hexaLine,
        1,
      );

      // Then
      api.thenTheStartIsRejected();
    });

    test('should_tell_the_screen_how_many_chips_a_sort_stack_holds', () async {
      // Given / When
      final api = await HexaSuiteTestApi().whenLevelStarts(
        HexaModes.hexaSort,
        1,
      );

      // Then
      api.thenSortStacksHoldAtMost(10);
    });
  });
}
