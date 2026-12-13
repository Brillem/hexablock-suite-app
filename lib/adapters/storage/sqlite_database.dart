import 'package:sqflite/sqflite.dart' as sqflite;

/// Port through which the SQLite adapters reach an open database, so they
/// never depend on how the framework layer opens or migrates the file.
abstract interface class ISqliteDatabase {
  /// The open SQLite database, opened lazily on first use.
  Future<sqflite.Database> get database;
}

/// Table names and column values the SQLite adapters and the schema share.
abstract final class SqliteTables {
  static const String localProgress = 'local_progress';
  static const String cachedLevels = 'cached_levels';
  static const String tutorialProgress = 'tutorial_progress';
  static const String savedGames = 'saved_games';

  static const String syncStatusPending = 'pending';
  static const String syncStatusSynced = 'synced';
}
