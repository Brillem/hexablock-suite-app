import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/dtos/level_sync_dtos.dart';

import '../../_support/apis/sqlite_level_cache_test_api.dart';
import '../../_support/mothers/level_sync_mother.dart';

void main() {
  group('SqliteLevelCache', () {
    late SqliteLevelCacheTestApi api;

    setUp(() {
      api = SqliteLevelCacheTestApi();
    });

    tearDown(() async {
      await api.dispose();
    });

    test('should_upsert_levels_ordered_by_level_order_and_compute_latest_updated_at_when_persisted', () async {
      // Arrange
      api.givenAnEmptySqliteLevelCache();

      // Act
      await api.whenLevelsAreUpsertedAndRead('fit', <CachedLevelRecord>[
        LevelSyncMother.fitCachedRecord(
          levelId: 16,
          order: 3,
          updatedAt: LevelSyncMother.t3,
        ),
        LevelSyncMother.fitCachedRecord(
          levelId: 1,
          order: 1,
          updatedAt: LevelSyncMother.t1,
        ),
        LevelSyncMother.fitCachedRecord(
          levelId: 2,
          order: 2,
          updatedAt: LevelSyncMother.t2,
        ),
      ]);

      // Assert
      api
        ..thenReadLevelIdsInOrderEqual(<String>['1', '2', '16'])
        ..thenLatestUpdatedAtEquals(LevelSyncMother.t3);
    });

    test('should_replace_existing_level_payload_and_order_when_same_game_id_and_level_id_are_upserted', () async {
      // Arrange
      api.givenAnEmptySqliteLevelCache();
      await api.givenUpsertedLevels(<CachedLevelRecord>[
        LevelSyncMother.fitCachedRecord(
          levelId: 1,
          order: 1,
          maxMoves: const <int>[2, 4, 6],
          updatedAt: LevelSyncMother.t1,
        ),
      ]);

      // Act
      await api.whenLevelsAreUpsertedAndRead('fit', <CachedLevelRecord>[
        LevelSyncMother.fitCachedRecord(
          levelId: 1,
          order: 5,
          maxMoves: const <int>[3, 6, 9],
          updatedAt: LevelSyncMother.t3,
        ),
      ]);
      await api.whenSingleLevelIsRead('fit', '1');

      // Assert
      api
        ..thenReadLevelIdsInOrderEqual(<String>['1'])
        ..thenLatestUpdatedAtEquals(LevelSyncMother.t3)
        ..thenSingleLevelMatches(
          expectedLevelId: '1',
          expectedOrder: 5,
          expectedPayloadSubstring: '[3,6,9]',
        );
    });

    test('should_cache_and_read_levels_for_hypothetical_fifth_game_id_when_new_variant_is_added', () async {
      // Arrange
      api.givenAnEmptySqliteLevelCache();

      // Act
      await api.whenLevelsAreUpsertedAndRead(
        LevelSyncMother.hypotheticalFifthGameId,
        <CachedLevelRecord>[
          LevelSyncMother.hypotheticalFifthGameRecord(
            levelId: '2',
            order: 2,
            updatedAt: LevelSyncMother.t2,
          ),
          LevelSyncMother.hypotheticalFifthGameRecord(
            levelId: '1',
            order: 1,
            updatedAt: LevelSyncMother.t1,
          ),
        ],
      );

      // Assert
      api
        ..thenReadLevelIdsInOrderEqual(<String>['1', '2'])
        ..thenLatestUpdatedAtEquals(LevelSyncMother.t2);
    });
  });
}
