import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/dtos/level_sync_dtos.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';
import 'package:hexablock_suite/domain/game/level_id.dart';

import '../../_support/apis/offline_first_level_file_source_test_api.dart';
import '../../_support/mothers/level_sync_mother.dart';

void main() {
  group('OfflineFirstLevelFileSource', () {
    test(
      'should_fall_back_to_bundled_assets_when_local_cache_is_empty',
      () async {
        // Given
        final api = OfflineFirstLevelFileSourceTestApi().givenEmptyLevelCache();

        // When
        await api.whenLevelsAreListed(HexaModes.hexaFit);
        await api.whenFitLevelIsLoaded(const LevelID(HexaModes.hexaFit, 1));

        // Then
        api
          ..thenListedLevelIdsEqual(<int>[1, 2])
          ..thenLoadedLevelIdEquals(const LevelID(HexaModes.hexaFit, 1))
          ..thenLoadedFitMaxMovesEqual(<int>[1, 2, 3]);
      },
    );

    test('should_override_bundled_level_with_cached_version_when_same_level_id_is_cached', () async {
      // Given
      final api = await OfflineFirstLevelFileSourceTestApi().givenCachedLevels(
        <CachedLevelRecord>[
          LevelSyncMother.fitCachedRecord(
            levelId: 1,
            order: 1,
            maxMoves: const <int>[4, 7, 10],
          ),
        ],
      );

      // When
      await api.whenLevelsAreListed(HexaModes.hexaFit);
      await api.whenFitLevelIsLoaded(const LevelID(HexaModes.hexaFit, 1));

      // Then
      api
        ..thenListedLevelIdsEqual(<int>[1, 2])
        ..thenLoadedFitMaxMovesEqual(<int>[4, 7, 10]);
    });

    test('should_append_and_order_newly_cached_remote_level_when_remote_adds_level_16', () async {
      // Given
      final api = await OfflineFirstLevelFileSourceTestApi().givenCachedLevels(
        <CachedLevelRecord>[
          LevelSyncMother.fitCachedRecord(
            levelId: 16,
            order: 16,
            maxMoves: const <int>[5, 8, 12],
          ),
        ],
      );

      // When
      await api.whenLevelsAreListed(HexaModes.hexaFit);
      await api.whenFitLevelIsLoaded(const LevelID(HexaModes.hexaFit, 16));

      // Then
      api
        ..thenListedLevelIdsEqual(<int>[1, 2, 16])
        ..thenLoadedLevelIdEquals(const LevelID(HexaModes.hexaFit, 16))
        ..thenLoadedFitMaxMovesEqual(<int>[5, 8, 12]);
    });
    test(
      'should_keep_fit_and_sort_orders_independent_when_both_receive_updates',
      () async {
        // Given
        final api = await OfflineFirstLevelFileSourceTestApi()
            .givenCachedLevels([
              LevelSyncMother.fitCachedRecord(levelId: 1, order: 4),
              LevelSyncMother.sortCachedRecord(
                levelId: 3,
                order: 1,
                goalsTarget: 8,
              ),
            ]);

        // When / Then
        await api.whenLevelsAreListed(HexaModes.hexaFit);
        api.thenListedLevelIdsEqual([2, 1]);
        await api.whenLevelsAreListed(HexaModes.hexaSort);
        api.thenListedLevelIdsEqual([1, 3, 2]);
        await api.whenSortLevelIsLoaded(const LevelID(HexaModes.hexaSort, 3));
        api.thenLoadedSortGoalEquals(8);
      },
    );
  });
}
