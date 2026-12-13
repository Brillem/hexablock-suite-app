import 'package:flutter_test/flutter_test.dart';

import '../../_support/apis/sqlite_progress_repository_test_api.dart';
import '../../_support/mothers/progress_sync_mother.dart';

void main() {
  group('SqliteProgressRepository', () {
    late SqliteProgressRepositoryTestApi api;

    setUp(() {
      api = SqliteProgressRepositoryTestApi();
    });

    tearDown(() async {
      await api.dispose();
    });

    test('should_persist_pending_entries_and_transition_to_synced_when_marked_synced', () async {
      // Arrange
      api.givenAnEmptySqliteProgressStore();
      await api.givenStoredLocalPendingEntry(
        gameId: 'lines',
        entry: ProgressSyncMother.linesScore(1840),
      );
      await api.givenStoredLocalPendingEntry(
        gameId: 'fit',
        entry: ProgressSyncMother.fitLevelStars(levelId: 1, stars: 3),
      );

      // Act
      await api.whenPendingEntriesAreMarkedSynced(
        gameId: 'lines',
        entryKeys: <String>['score'],
      );

      // Assert
      await api.thenScoreForGameEquals('lines', 1840);
      await api.thenFitStarsForLevelEqual(levelId: 1, expectedStars: 3);
      await api.thenPendingKeysForGameEqual('lines', <String>[]);
      await api.thenPendingKeysForGameEqual('fit', <String>['level:1']);
    });

    test('should_never_downgrade_best_local_records_when_worse_local_or_remote_values_arrive', () async {
      // Arrange
      api.givenAnEmptySqliteProgressStore();
      await api.givenStoredSyncedEntry(
        gameId: 'lines',
        entry: ProgressSyncMother.linesScore(5000),
      );
      await api.givenStoredSyncedEntry(
        gameId: 'fit',
        entry: ProgressSyncMother.fitLevelStars(levelId: 2, stars: 3),
      );
      await api.givenStoredSyncedEntry(
        gameId: 'sort',
        entry: ProgressSyncMother.sortLevelMoves(levelId: 1, moves: 8),
      );

      // Act
      await api.whenLocalEntryIsUpserted(
        gameId: 'lines',
        entry: ProgressSyncMother.linesScore(2200),
      );
      await api.whenRemoteEntryIsMerged(
        gameId: 'fit',
        entry: ProgressSyncMother.fitLevelStars(levelId: 2, stars: 1),
      );
      await api.whenRemoteEntryIsMerged(
        gameId: 'sort',
        entry: ProgressSyncMother.sortLevelMoves(levelId: 1, moves: 15),
      );

      // Assert
      await api.thenScoreForGameEquals('lines', 5000);
      await api.thenFitStarsForLevelEqual(levelId: 2, expectedStars: 3);
      await api.thenSortMovesForLevelEqual(levelId: 1, expectedMoves: 8);
      await api.thenPendingKeysForGameEqual('lines', <String>[]);
      await api.thenPendingKeysForGameEqual('fit', <String>['level:2']);
      await api.thenPendingKeysForGameEqual('sort', <String>['level:1']);
    });

    test('should_upgrade_local_record_and_mark_synced_when_remote_entry_is_strictly_better', () async {
      // Arrange
      api.givenAnEmptySqliteProgressStore();
      await api.givenStoredLocalPendingEntry(
        gameId: 'sort',
        entry: ProgressSyncMother.sortLevelMoves(levelId: 3, moves: 16),
      );

      // Act
      await api.whenRemoteEntryIsMerged(
        gameId: 'sort',
        entry: ProgressSyncMother.sortLevelMoves(levelId: 3, moves: 10),
      );

      // Assert
      await api.thenSortMovesForLevelEqual(levelId: 3, expectedMoves: 10);
      await api.thenPendingKeysForGameEqual('sort', <String>[]);
    });

    test('should_store_and_sync_progress_for_hypothetical_fifth_game_id_when_new_variant_is_added', () async {
      // Arrange
      api.givenAnEmptySqliteProgressStore();

      // Act
      await api.whenLocalEntryIsUpserted(
        gameId: ProgressSyncMother.hypotheticalFifthGameId,
        entry: ProgressSyncMother.linesScore(9900),
      );

      // Assert
      await api.thenScoreForGameEquals(
        ProgressSyncMother.hypotheticalFifthGameId,
        9900,
      );
      await api.thenPendingKeysForGameEqual(
        ProgressSyncMother.hypotheticalFifthGameId,
        <String>['score'],
      );
    });

    test('should_keep_best_scores_stars_and_sort_moves_offline_after_an_app_restart', () async {
      // Arrange
      api.givenAFileBackedSqliteProgressStore();
      await api.givenStoredLocalPendingEntry(
        gameId: 'lines',
        entry: ProgressSyncMother.linesScore(1840),
      );
      await api.givenStoredLocalPendingEntry(
        gameId: 'merge',
        entry: ProgressSyncMother.mergeScore(512),
      );
      await api.givenStoredLocalPendingEntry(
        gameId: 'fit',
        entry: ProgressSyncMother.fitLevelStars(levelId: 2, stars: 3),
      );
      await api.givenStoredLocalPendingEntry(
        gameId: 'sort',
        entry: ProgressSyncMother.sortLevelMoves(levelId: 1, moves: 14),
      );

      // Act
      await api.whenTheAppRestarts();

      // Assert
      await api.thenScoreForGameEquals('lines', 1840);
      await api.thenScoreForGameEquals('merge', 512);
      await api.thenFitStarsForLevelEqual(levelId: 2, expectedStars: 3);
      await api.thenSortMovesForLevelEqual(levelId: 1, expectedMoves: 14);
      await api.thenPendingKeysForGameEqual('lines', <String>['score']);
      await api.thenPendingKeysForGameEqual('sort', <String>['level:1']);
    });

    test('should_keep_the_best_score_and_the_best_tile_when_merge_runs_improve_either', () async {
      // Arrange
      api.givenAnEmptySqliteProgressStore();
      await api.givenStoredSyncedEntry(
        gameId: 'merge',
        entry: ProgressSyncMother.mergeScore(900, bestTile: 128),
      );

      // Act
      await api.whenLocalEntryIsUpserted(
        gameId: 'merge',
        entry: ProgressSyncMother.mergeScore(400, bestTile: 256),
      );
      await api.whenLocalEntryIsUpserted(
        gameId: 'merge',
        entry: ProgressSyncMother.mergeScore(1200, bestTile: 64),
      );

      // Assert
      await api.thenScoreForGameEquals('merge', 1200);
      await api.thenBestTileForGameEquals('merge', 256);
      await api.thenPendingKeysForGameEqual('merge', <String>['score']);
    });

    test('should_stay_synced_when_a_merge_run_improves_neither_best', () async {
      // Arrange
      api.givenAnEmptySqliteProgressStore();
      await api.givenStoredSyncedEntry(
        gameId: 'merge',
        entry: ProgressSyncMother.mergeScore(900, bestTile: 256),
      );

      // Act
      await api.whenLocalEntryIsUpserted(
        gameId: 'merge',
        entry: ProgressSyncMother.mergeScore(500, bestTile: 128),
      );

      // Assert
      await api.thenScoreForGameEquals('merge', 900);
      await api.thenBestTileForGameEquals('merge', 256);
      await api.thenPendingKeysForGameEqual('merge', <String>[]);
    });

    test('should_combine_remote_and_local_merge_bests_and_stay_pending_when_local_has_a_better_one', () async {
      // Arrange
      api.givenAnEmptySqliteProgressStore();
      await api.givenStoredSyncedEntry(
        gameId: 'merge',
        entry: ProgressSyncMother.mergeScore(300, bestTile: 512),
      );

      // Act
      await api.whenRemoteEntryIsMerged(
        gameId: 'merge',
        entry: ProgressSyncMother.mergeScore(800, bestTile: 128),
      );

      // Assert
      await api.thenScoreForGameEquals('merge', 800);
      await api.thenBestTileForGameEquals('merge', 512);
      await api.thenPendingKeysForGameEqual('merge', <String>['score']);
    });

    test(
      'should_read_no_best_tile_when_a_stored_score_predates_best_tiles',
      () async {
        // Arrange
        api.givenAnEmptySqliteProgressStore();
        await api.givenStoredSyncedEntry(
          gameId: 'merge',
          entry: ProgressSyncMother.mergeScore(700),
        );

        // Assert
        await api.thenScoreForGameEquals('merge', 700);
        await api.thenBestTileForGameEquals('merge', null);
      },
    );
  });
}
