import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/progress/sqlite_progress_repository.dart';
import 'package:hexablock_suite/application/dtos/sync_progress_dtos.dart';
import 'package:hexablock_suite/domain/progress/progress_entry.dart';
import 'package:hexablock_suite/infrastructure/storage/local_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Testing API driving [SqliteProgressRepository] against real in-memory FFI SQLite.
final class SqliteProgressRepositoryTestApi {
  static bool _ffiInitialized = false;

  late LocalDatabase _localDatabase;
  late SqliteProgressRepository _sut;
  List<PendingProgressEntry>? _listedPending;

  static void _ensureFfiInitialized() {
    if (!_ffiInitialized) {
      sqfliteFfiInit();
      _ffiInitialized = true;
    }
  }

  // --- GIVEN ---

  SqliteProgressRepositoryTestApi givenAnEmptySqliteProgressStore() {
    _ensureFfiInitialized();
    _localDatabase = LocalDatabase(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    _sut = SqliteProgressRepository(localDatabase: _localDatabase);
    return this;
  }

  Future<SqliteProgressRepositoryTestApi> givenStoredLocalPendingEntry({
    required String gameId,
    required ProgressEntry entry,
  }) async {
    await _sut.upsertLocalPending(gameId: gameId, entry: entry);
    return this;
  }

  Future<SqliteProgressRepositoryTestApi> givenStoredSyncedEntry({
    required String gameId,
    required ProgressEntry entry,
  }) async {
    final stored = await _sut.upsertLocalPending(gameId: gameId, entry: entry);
    await _sut.markSynced(gameId: gameId, entryKeys: <String>[stored.entryKey]);
    return this;
  }

  // --- WHEN ---

  Future<SqliteProgressRepositoryTestApi> whenLocalEntryIsUpserted({
    required String gameId,
    required ProgressEntry entry,
  }) async {
    await _sut.upsertLocalPending(gameId: gameId, entry: entry);
    return this;
  }

  Future<SqliteProgressRepositoryTestApi> whenPendingEntriesAreMarkedSynced({
    required String gameId,
    required List<String> entryKeys,
  }) async {
    await _sut.markSynced(gameId: gameId, entryKeys: entryKeys);
    _listedPending = await _sut.listPending();
    return this;
  }

  Future<SqliteProgressRepositoryTestApi> whenRemoteEntryIsMerged({
    required String gameId,
    required ProgressEntry entry,
  }) async {
    await _sut.mergeRemoteEntry(gameId: gameId, entry: entry);
    _listedPending = await _sut.listPending();
    return this;
  }

  // --- THEN ---

  Future<void> thenScoreForGameEquals(String gameId, int expectedPoints) async {
    final entries = await _sut.readAllForGame(gameId);
    final score = entries.whereType<ScoreEntry>().single;
    expect(score.points, expectedPoints);
  }

  Future<void> thenFitStarsForLevelEqual({
    required int levelId,
    required int expectedStars,
  }) async {
    final entries = await _sut.readAllForGame('fit');
    final rated = entries.whereType<LevelRated>().singleWhere(
      (entry) => entry.levelId.id == levelId,
    );
    expect(rated.stars, expectedStars);
  }

  Future<void> thenSortMovesForLevelEqual({
    required int levelId,
    required int expectedMoves,
  }) async {
    final entries = await _sut.readAllForGame('sort');
    final completed = entries.whereType<LevelCompleted>().singleWhere(
      (entry) => entry.levelId.id == levelId,
    );
    expect(completed.moves, expectedMoves);
  }

  Future<void> thenPendingKeysForGameEqual(
    String gameId,
    List<String> expectedEntryKeys,
  ) async {
    final pending = _listedPending ?? await _sut.listPending();
    expect(
      pending
          .where((item) => item.gameId == gameId)
          .map((item) => item.entryKey)
          .toList(),
      expectedEntryKeys,
    );
  }

  Future<void> dispose() async {
    await _localDatabase.close();
  }
}
