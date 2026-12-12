import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../_support/apis/hexa_suite_test_api.dart';
import '../_support/apis/run_registry_test_api.dart';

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

    test('should_reject_merge_when_its_module_is_missing', () async {
      // Given
      final api = RunRegistryTestApi();
      await api.givenAnActiveLinesRun();

      // When
      await api.whenMergeStarts();

      // Then
      api.thenLinesRemainsActiveAfter<StateError>();
    });

    test(
      'should_preserve_lines_when_its_module_is_registered_as_merge',
      () async {
        // Given
        final api = RunRegistryTestApi(registerLinesAsMerge: true);
        await api.givenAnActiveLinesRun();

        // When
        await api.whenMergeStarts();

        // Then
        api.thenLinesRemainsActiveAfter<ArgumentError>();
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
