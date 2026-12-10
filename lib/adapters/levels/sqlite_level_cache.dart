import 'package:sqflite/sqflite.dart' as sqflite;

import '../../application/dtos/level_sync_dtos.dart';
import '../../application/ports/i_local_level_cache.dart';
import '../../infrastructure/storage/local_database.dart';

/// SQLite-backed implementation of [ILocalLevelCache] operating over the
/// Open/Closed `cached_levels` table managed by [LocalDatabase].
final class SqliteLevelCache implements ILocalLevelCache {
  const SqliteLevelCache({required this._localDatabase});

  final LocalDatabase _localDatabase;

  @override
  Future<List<CachedLevelRecord>> readLevels(String gameId) async {
    final db = await _localDatabase.database;
    final rows = await db.query(
      LocalDatabase.cachedLevelsTable,
      where: 'game_id = ?',
      whereArgs: <Object>[gameId],
      orderBy: 'level_order ASC, level_id ASC',
    );
    return rows.map(_rowToRecord).toList(growable: false);
  }

  @override
  Future<CachedLevelRecord?> readLevel(String gameId, String levelId) async {
    final db = await _localDatabase.database;
    final rows = await db.query(
      LocalDatabase.cachedLevelsTable,
      where: 'game_id = ? AND level_id = ?',
      whereArgs: <Object>[gameId, levelId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _rowToRecord(rows.single);
  }

  @override
  Future<DateTime?> getLatestUpdatedAt(String gameId) async {
    final db = await _localDatabase.database;
    final rows = await db.rawQuery(
      'SELECT MAX(updated_at) AS latest FROM ${LocalDatabase.cachedLevelsTable} WHERE game_id = ?',
      <Object>[gameId],
    );
    if (rows.isEmpty) return null;
    final latest = rows.single['latest'];
    if (latest is! String || latest.trim().isEmpty) return null;
    return DateTime.parse(latest).toUtc();
  }

  @override
  Future<void> upsertLevels(List<CachedLevelRecord> levels) async {
    if (levels.isEmpty) return;

    final db = await _localDatabase.database;
    await db.transaction((txn) async {
      for (final level in levels) {
        await txn.insert(LocalDatabase.cachedLevelsTable, <String, Object?>{
          'game_id': level.gameId,
          'level_id': level.levelId,
          'level_order': level.order,
          'payload_json': level.payloadJson,
          'updated_at': level.updatedAt.toUtc().toIso8601String(),
        }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
      }
    });
  }

  static CachedLevelRecord _rowToRecord(Map<String, Object?> row) =>
      CachedLevelRecord(
        gameId: row['game_id']! as String,
        levelId: row['level_id']! as String,
        order: (row['level_order']! as num).toInt(),
        payloadJson: row['payload_json']! as String,
        updatedAt: DateTime.parse(row['updated_at']! as String).toUtc(),
      );
}
