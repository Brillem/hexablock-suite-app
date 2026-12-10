import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/levels/sqlite_level_cache.dart';
import 'package:hexablock_suite/application/dtos/level_sync_dtos.dart';
import 'package:hexablock_suite/infrastructure/storage/local_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Testing API driving [SqliteLevelCache] against real in-memory FFI SQLite.
final class SqliteLevelCacheTestApi {
  static bool _ffiInitialized = false;

  late LocalDatabase _localDatabase;
  late SqliteLevelCache _sut;
  List<CachedLevelRecord>? _readLevels;
  CachedLevelRecord? _readSingle;
  DateTime? _latestUpdatedAt;

  static void _ensureFfiInitialized() {
    if (!_ffiInitialized) {
      sqfliteFfiInit();
      _ffiInitialized = true;
    }
  }

  // --- GIVEN ---

  SqliteLevelCacheTestApi givenAnEmptySqliteLevelCache() {
    _ensureFfiInitialized();
    _localDatabase = LocalDatabase(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    _sut = SqliteLevelCache(localDatabase: _localDatabase);
    return this;
  }

  Future<SqliteLevelCacheTestApi> givenUpsertedLevels(
    List<CachedLevelRecord> records,
  ) async {
    await _sut.upsertLevels(records);
    return this;
  }

  // --- WHEN ---

  Future<SqliteLevelCacheTestApi> whenLevelsAreUpsertedAndRead(
    String gameId,
    List<CachedLevelRecord> records,
  ) async {
    await _sut.upsertLevels(records);
    _readLevels = await _sut.readLevels(gameId);
    _latestUpdatedAt = await _sut.getLatestUpdatedAt(gameId);
    return this;
  }

  Future<SqliteLevelCacheTestApi> whenSingleLevelIsRead(
    String gameId,
    String levelId,
  ) async {
    _readSingle = await _sut.readLevel(gameId, levelId);
    return this;
  }

  // --- THEN ---

  void thenReadLevelIdsInOrderEqual(List<String> expectedLevelIds) {
    expect(
      _readLevels!.map((record) => record.levelId).toList(),
      expectedLevelIds,
    );
  }

  void thenLatestUpdatedAtEquals(DateTime? expectedTimestamp) {
    expect(_latestUpdatedAt, expectedTimestamp);
  }

  void thenSingleLevelMatches({
    required String expectedLevelId,
    required int expectedOrder,
    required String expectedPayloadSubstring,
  }) {
    expect(_readSingle, isNotNull);
    expect(_readSingle!.levelId, expectedLevelId);
    expect(_readSingle!.order, expectedOrder);
    expect(_readSingle!.payloadJson, contains(expectedPayloadSubstring));
  }

  Future<void> dispose() async {
    await _localDatabase.close();
  }
}
