import 'package:flutter_test/flutter_test.dart';

import '../../_support/apis/local_database_test_api.dart';
import '../../_support/mothers/local_storage_mother.dart';

void main() {
  group('LocalDatabase', () {
    late LocalDatabaseTestApi api;

    setUp(() {
      api = LocalDatabaseTestApi();
    });

    tearDown(() async {
      await api.dispose();
    });

    test('should_create_versioned_progress_and_cached_levels_tables_idempotently_when_opened', () async {
      // Arrange
      api.givenAnInMemoryLocalDatabase();

      // Act
      await api.whenDatabaseIsOpened();
      await api.whenDatabaseIsAccessedASecondTime();
      await api.whenSchemaCreationIsReapplied();

      // Assert
      await api.thenSchemaVersionAndTablesExist();
      api.thenSameOpenDatabaseInstanceWasReused();
    });

    test('should_insert_and_update_progress_by_composite_game_id_and_entry_key_when_upserting_rows', () async {
      // Arrange
      await api.givenAnOpenedInMemoryLocalDatabase();
      await api.givenExistingProgressRow(
        LocalStorageMother.progressRow(
          gameId: LocalStorageMother.linesGameId,
          entryKey: 'best_score',
          payload: <String, Object?>{'bestScore': 1200},
          syncStatus: 'pending',
        ),
      );

      // Act
      await api.whenProgressRowIsUpserted(
        LocalStorageMother.progressRow(
          gameId: LocalStorageMother.linesGameId,
          entryKey: 'best_score',
          payload: <String, Object?>{'bestScore': 3400},
          syncStatus: 'synced',
        ),
      );
      await api.whenProgressRowWithoutExplicitSyncStatusIsInserted(
        gameId: LocalStorageMother.fitGameId,
        entryKey: 'level_1',
        payload: <String, Object?>{'stars': 3},
      );

      // Assert
      await api.thenTotalProgressRowsCountEquals(2);
      await api.thenProgressEntryMatches(
        gameId: LocalStorageMother.linesGameId,
        entryKey: 'best_score',
        expectedPayload: <String, Object?>{'bestScore': 3400},
        expectedSyncStatus: 'synced',
      );
      await api.thenProgressEntryMatches(
        gameId: LocalStorageMother.fitGameId,
        entryKey: 'level_1',
        expectedPayload: <String, Object?>{'stars': 3},
        expectedSyncStatus: 'pending',
      );
    });

    test('should_insert_and_update_cached_levels_by_composite_game_id_and_level_id_when_upserting_levels', () async {
      // Arrange
      await api.givenAnOpenedInMemoryLocalDatabase();
      await api.givenExistingCachedLevelRow(
        LocalStorageMother.cachedLevelRow(
          gameId: LocalStorageMother.fitGameId,
          levelId: 'fit_02',
          levelOrder: 2,
          payload: <String, Object?>{'radius': 2, 'version': 1},
        ),
      );

      // Act
      await api.whenCachedLevelRowIsUpserted(
        LocalStorageMother.cachedLevelRow(
          gameId: LocalStorageMother.fitGameId,
          levelId: 'fit_01',
          levelOrder: 1,
          payload: <String, Object?>{'radius': 1, 'version': 1},
        ),
      );
      await api.whenCachedLevelRowIsUpserted(
        LocalStorageMother.cachedLevelRow(
          gameId: LocalStorageMother.fitGameId,
          levelId: 'fit_02',
          levelOrder: 2,
          payload: <String, Object?>{'radius': 3, 'version': 2},
        ),
      );

      // Assert
      await api.thenCachedLevelsForGameMatchInOrder(
        gameId: LocalStorageMother.fitGameId,
        expectedOrderedLevelIds: <String>['fit_01', 'fit_02'],
        expectedPayloadsByLevelId: <String, Map<String, Object?>>{
          'fit_01': <String, Object?>{'radius': 1, 'version': 1},
          'fit_02': <String, Object?>{'radius': 3, 'version': 2},
        },
      );
    });

    test('should_store_progress_and_levels_for_a_hypothetical_fifth_game_id_without_schema_changes_when_new_variant_is_introduced', () async {
      // Arrange
      await api.givenAnOpenedInMemoryLocalDatabase();

      // Act
      await api.whenProgressRowIsUpserted(
        LocalStorageMother.progressRow(
          gameId: LocalStorageMother.hypotheticalFifthGameId,
          entryKey: 'endless_high_score',
          payload: <String, Object?>{'bestScore': 9900, 'combo': 7},
        ),
      );
      await api.whenCachedLevelRowIsUpserted(
        LocalStorageMother.cachedLevelRow(
          gameId: LocalStorageMother.hypotheticalFifthGameId,
          levelId: 'blast_01',
          levelOrder: 1,
          payload: <String, Object?>{'waves': 5},
        ),
      );

      // Assert
      await api.thenProgressEntryMatches(
        gameId: LocalStorageMother.hypotheticalFifthGameId,
        entryKey: 'endless_high_score',
        expectedPayload: <String, Object?>{'bestScore': 9900, 'combo': 7},
        expectedSyncStatus: 'pending',
      );
      await api.thenCachedLevelsForGameMatchInOrder(
        gameId: LocalStorageMother.hypotheticalFifthGameId,
        expectedOrderedLevelIds: <String>['blast_01'],
        expectedPayloadsByLevelId: <String, Map<String, Object?>>{
          'blast_01': <String, Object?>{'waves': 5},
        },
      );
    });

    test(
      'should_mark_database_closed_and_allow_repeated_close_calls_when_closed',
      () async {
        // Arrange
        await api.givenAnOpenedInMemoryLocalDatabase();

        // Act
        await api.whenDatabaseIsClosed();
        await api.whenDatabaseIsClosed();

        // Assert
        api.thenDatabaseIsClosedCleanly();
      },
    );

    test('should_add_new_tables_and_keep_existing_progress_when_a_version_one_database_is_upgraded', () async {
      // Arrange
      await api.givenAVersionOneDatabaseFileWithProgressRow(
        LocalStorageMother.progressRow(
          entryKey: 'score',
          payload: <String, Object?>{'type': 'score', 'points': 900},
        ),
      );

      // Act
      await api.whenDatabaseIsOpened();

      // Assert
      await api.thenEveryCurrentTableExists();
      await api.thenProgressEntryMatches(
        gameId: LocalStorageMother.linesGameId,
        entryKey: 'score',
        expectedPayload: <String, Object?>{'type': 'score', 'points': 900},
        expectedSyncStatus: 'pending',
      );
    });
  });
}
