import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/infrastructure/storage/local_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Testing API driving [LocalDatabase] against an isolated in-memory FFI SQLite engine.
final class LocalDatabaseTestApi {
  static bool _ffiInitialized = false;

  late LocalDatabase _localDatabase;
  Database? _firstOpenedDb;
  Database? _secondOpenedDb;
  Directory? _directory;

  static void _ensureFfiInitialized() {
    if (!_ffiInitialized) {
      sqfliteFfiInit();
      _ffiInitialized = true;
    }
  }

  // --- GIVEN ---

  LocalDatabaseTestApi givenAnInMemoryLocalDatabase() {
    _ensureFfiInitialized();
    _localDatabase = LocalDatabase(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    return this;
  }

  Future<LocalDatabaseTestApi> givenAnOpenedInMemoryLocalDatabase() async {
    givenAnInMemoryLocalDatabase();
    _firstOpenedDb = await _localDatabase.database;
    return this;
  }

  Future<LocalDatabaseTestApi> givenExistingProgressRow(
    Map<String, Object?> row,
  ) async {
    final db = await _localDatabase.database;
    await db.insert(
      LocalDatabase.localProgressTable,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return this;
  }

  Future<LocalDatabaseTestApi> givenExistingCachedLevelRow(
    Map<String, Object?> row,
  ) async {
    final db = await _localDatabase.database;
    await db.insert(
      LocalDatabase.cachedLevelsTable,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return this;
  }

  /// Writes a database file exactly as schema version 1 shipped it.
  Future<LocalDatabaseTestApi> givenAVersionOneDatabaseFileWithProgressRow(
    Map<String, Object?> row,
  ) async {
    _ensureFfiInitialized();
    _directory = Directory.systemTemp.createTempSync('hexa_db_v1_');
    final path = p.join(
      _directory!.path,
      LocalDatabase.defaultDatabaseFileName,
    );
    final legacy = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute('''
            CREATE TABLE ${LocalDatabase.localProgressTable} (
              game_id TEXT NOT NULL,
              entry_key TEXT NOT NULL,
              payload_json TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              sync_status TEXT NOT NULL DEFAULT 'pending',
              PRIMARY KEY (game_id, entry_key)
            )
          ''');
          await db.execute('''
            CREATE TABLE ${LocalDatabase.cachedLevelsTable} (
              game_id TEXT NOT NULL,
              level_id TEXT NOT NULL,
              level_order INTEGER NOT NULL,
              payload_json TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              PRIMARY KEY (game_id, level_id)
            )
          ''');
        },
      ),
    );
    await legacy.insert(LocalDatabase.localProgressTable, row);
    await legacy.close();
    _localDatabase = LocalDatabase(
      databaseFactory: databaseFactoryFfi,
      databasePath: path,
    );
    return this;
  }

  // --- WHEN ---

  Future<LocalDatabaseTestApi> whenDatabaseIsOpened() async {
    _firstOpenedDb = await _localDatabase.database;
    return this;
  }

  Future<LocalDatabaseTestApi> whenDatabaseIsAccessedASecondTime() async {
    _secondOpenedDb = await _localDatabase.database;
    return this;
  }

  Future<LocalDatabaseTestApi> whenSchemaCreationIsReapplied() async {
    final db = await _localDatabase.database;
    await LocalDatabase.createSchema(db);
    return this;
  }

  Future<LocalDatabaseTestApi> whenProgressRowIsUpserted(
    Map<String, Object?> row,
  ) async {
    final db = await _localDatabase.database;
    await db.insert(
      LocalDatabase.localProgressTable,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return this;
  }

  Future<LocalDatabaseTestApi>
  whenProgressRowWithoutExplicitSyncStatusIsInserted({
    required String gameId,
    required String entryKey,
    required Map<String, Object?> payload,
    String updatedAt = '2026-10-23T12:00:00Z',
  }) async {
    final db = await _localDatabase.database;
    await db.insert(LocalDatabase.localProgressTable, <String, Object?>{
      'game_id': gameId,
      'entry_key': entryKey,
      'payload_json': jsonEncode(payload),
      'updated_at': updatedAt,
    });
    return this;
  }

  Future<LocalDatabaseTestApi> whenCachedLevelRowIsUpserted(
    Map<String, Object?> row,
  ) async {
    final db = await _localDatabase.database;
    await db.insert(
      LocalDatabase.cachedLevelsTable,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return this;
  }

  Future<LocalDatabaseTestApi> whenDatabaseIsClosed() async {
    await _localDatabase.close();
    return this;
  }

  // --- THEN ---

  Future<void> thenSchemaVersionAndTablesExist() async {
    final db = _firstOpenedDb!;
    expect(await db.getVersion(), LocalDatabase.schemaVersion);

    final tables = await db.query(
      'sqlite_master',
      columns: <String>['name'],
      where: 'type = ? AND name IN (?, ?)',
      whereArgs: <Object>[
        'table',
        LocalDatabase.localProgressTable,
        LocalDatabase.cachedLevelsTable,
      ],
    );
    final tableNames = tables.map((row) => row['name']! as String).toSet();
    expect(
      tableNames,
      containsAll(<String>[
        LocalDatabase.localProgressTable,
        LocalDatabase.cachedLevelsTable,
      ]),
    );
  }

  void thenSameOpenDatabaseInstanceWasReused() {
    expect(_firstOpenedDb, isNotNull);
    expect(_secondOpenedDb, same(_firstOpenedDb));
    expect(_localDatabase.isOpen, isTrue);
  }

  Future<void> thenProgressEntryMatches({
    required String gameId,
    required String entryKey,
    required Map<String, Object?> expectedPayload,
    required String expectedSyncStatus,
  }) async {
    final db = await _localDatabase.database;
    final rows = await db.query(
      LocalDatabase.localProgressTable,
      where: 'game_id = ? AND entry_key = ?',
      whereArgs: <Object>[gameId, entryKey],
    );
    expect(rows, hasLength(1));
    final row = rows.single;
    expect(jsonDecode(row['payload_json']! as String), expectedPayload);
    expect(row['sync_status'], expectedSyncStatus);
  }

  Future<void> thenTotalProgressRowsCountEquals(int expectedCount) async {
    final db = await _localDatabase.database;
    final rows = await db.query(LocalDatabase.localProgressTable);
    expect(rows, hasLength(expectedCount));
  }

  Future<void> thenCachedLevelsForGameMatchInOrder({
    required String gameId,
    required List<String> expectedOrderedLevelIds,
    Map<String, Map<String, Object?>>? expectedPayloadsByLevelId,
  }) async {
    final db = await _localDatabase.database;
    final rows = await db.query(
      LocalDatabase.cachedLevelsTable,
      where: 'game_id = ?',
      whereArgs: <Object>[gameId],
      orderBy: 'level_order ASC',
    );
    expect(
      rows.map((row) => row['level_id']! as String).toList(),
      expectedOrderedLevelIds,
    );
    if (expectedPayloadsByLevelId != null) {
      for (final row in rows) {
        final levelId = row['level_id']! as String;
        if (expectedPayloadsByLevelId.containsKey(levelId)) {
          expect(
            jsonDecode(row['payload_json']! as String),
            expectedPayloadsByLevelId[levelId],
          );
        }
      }
    }
  }

  void thenDatabaseIsClosedCleanly() {
    expect(_localDatabase.isOpen, isFalse);
  }

  Future<void> thenEveryCurrentTableExists() async {
    final db = await _localDatabase.database;
    expect(await db.getVersion(), LocalDatabase.schemaVersion);
    final tables = await db.query(
      'sqlite_master',
      columns: <String>['name'],
      where: 'type = ?',
      whereArgs: <Object>['table'],
    );
    expect(
      tables.map((row) => row['name']! as String),
      containsAll(<String>[
        LocalDatabase.localProgressTable,
        LocalDatabase.cachedLevelsTable,
        LocalDatabase.tutorialProgressTable,
        LocalDatabase.savedGamesTable,
      ]),
    );
  }

  Future<void> dispose() async {
    await _localDatabase.close();
    final directory = _directory;
    if (directory != null && directory.existsSync()) {
      directory.deleteSync(recursive: true);
    }
  }
}
