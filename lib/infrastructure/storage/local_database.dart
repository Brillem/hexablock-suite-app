import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;

import '../../adapters/storage/sqlite_database.dart';

/// Encapsulates opening, versioned DDL initialization, and closing of the local SQLite database.
///
/// Schema changes are additive: every table is created with
/// `CREATE TABLE IF NOT EXISTS`, so upgrading an older file re-runs
/// [createSchema] and only the missing tables are added.
///
/// Both `local_progress` and `cached_levels` are keyed by an open `game_id TEXT`
/// column (without restricting `game_id` to a fixed enumeration) so new game
/// variants can persist progress and levels without altering the database schema.
final class LocalDatabase implements ISqliteDatabase {
  LocalDatabase({
    sqflite.DatabaseFactory? databaseFactory,
    this._databasePath,
    this._databaseFileName = defaultDatabaseFileName,
  }) : _databaseFactory = databaseFactory ?? sqflite.databaseFactory;

  static const int schemaVersion = 2;
  static const String defaultDatabaseFileName = 'hexablock_suite.db';

  static const String localProgressTable = SqliteTables.localProgress;
  static const String cachedLevelsTable = SqliteTables.cachedLevels;
  static const String tutorialProgressTable = SqliteTables.tutorialProgress;
  static const String savedGamesTable = SqliteTables.savedGames;

  static const String syncStatusPending = SqliteTables.syncStatusPending;
  static const String syncStatusSynced = SqliteTables.syncStatusSynced;

  final sqflite.DatabaseFactory _databaseFactory;
  final String? _databasePath;
  final String _databaseFileName;

  sqflite.Database? _database;
  Future<sqflite.Database>? _openingDatabase;

  /// Whether an underlying SQLite connection is currently open.
  bool get isOpen => _database?.isOpen ?? false;

  /// Lazily opens and returns the versioned SQLite [sqflite.Database] instance.
  @override
  Future<sqflite.Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }

    final inFlight = _openingDatabase;
    if (inFlight != null) {
      return inFlight;
    }

    final opening = _open();
    _openingDatabase = opening;
    try {
      final opened = await opening;
      _database = opened;
      return opened;
    } finally {
      if (identical(_openingDatabase, opening)) {
        _openingDatabase = null;
      }
    }
  }

  /// Closes the active SQLite connection if open. Safe to call multiple times.
  Future<void> close() async {
    final inFlight = _openingDatabase;
    _openingDatabase = null;

    sqflite.Database? dbToClose = _database;
    _database = null;

    if (inFlight != null) {
      dbToClose = await inFlight;
    }

    if (dbToClose != null && dbToClose.isOpen) {
      await dbToClose.close();
    }
  }

  /// Creates every table and index of the current version idempotently on [executor].
  static Future<void> createSchema(sqflite.DatabaseExecutor executor) async {
    await executor.execute('''
      CREATE TABLE IF NOT EXISTS $localProgressTable (
        game_id TEXT NOT NULL,
        entry_key TEXT NOT NULL,
        payload_json TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status TEXT NOT NULL DEFAULT '$syncStatusPending'
          CHECK (sync_status IN ('$syncStatusPending', '$syncStatusSynced')),
        PRIMARY KEY (game_id, entry_key)
      )
    ''');

    await executor.execute('''
      CREATE TABLE IF NOT EXISTS $cachedLevelsTable (
        game_id TEXT NOT NULL,
        level_id TEXT NOT NULL,
        level_order INTEGER NOT NULL,
        payload_json TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        PRIMARY KEY (game_id, level_id)
      )
    ''');

    await executor.execute('''
      CREATE INDEX IF NOT EXISTS idx_cached_levels_game_order
      ON $cachedLevelsTable (game_id, level_order)
    ''');

    // Version 2: which tutorials the player has already seen.
    await executor.execute('''
      CREATE TABLE IF NOT EXISTS $tutorialProgressTable (
        tutorial_id TEXT NOT NULL PRIMARY KEY,
        seen_at TEXT NOT NULL
      )
    ''');

    // Version 2: the game left in progress in each mode, as a replay journal.
    await executor.execute('''
      CREATE TABLE IF NOT EXISTS $savedGamesTable (
        mode TEXT NOT NULL PRIMARY KEY,
        payload_json TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  Future<sqflite.Database> _open() async {
    final resolvedPath =
        _databasePath ??
        p.join(await _databaseFactory.getDatabasesPath(), _databaseFileName);
    final isInMemory = resolvedPath == sqflite.inMemoryDatabasePath;

    return _databaseFactory.openDatabase(
      resolvedPath,
      options: sqflite.OpenDatabaseOptions(
        version: schemaVersion,
        singleInstance: !isInMemory,
        onCreate: (db, _) => createSchema(db),
        onUpgrade: (db, _, _) => createSchema(db),
      ),
    );
  }
}
