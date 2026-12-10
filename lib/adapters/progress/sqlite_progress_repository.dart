import 'package:sqflite/sqflite.dart' as sqflite;

import '../../application/dtos/sync_progress_dtos.dart';
import '../../application/ports/i_local_progress_store.dart';
import '../../domain/progress/progress_entry.dart';
import '../../infrastructure/storage/local_database.dart';
import 'progress_storage_codec.dart';

/// SQLite-backed implementation of [ILocalProgressStore] operating over the
/// Open/Closed `local_progress` table managed by [LocalDatabase].
final class SqliteProgressRepository implements ILocalProgressStore {
  SqliteProgressRepository({
    required this._localDatabase,
    this._codec = const ProgressStorageCodec(),
    this._clock,
  });

  final LocalDatabase _localDatabase;
  final ProgressStorageCodec _codec;
  final DateTime Function()? _clock;

  DateTime _nowUtc() => (_clock?.call() ?? DateTime.now()).toUtc();

  @override
  Future<List<ProgressEntry>> readAllForGame(String gameId) async {
    final db = await _localDatabase.database;
    final rows = await db.query(
      LocalDatabase.localProgressTable,
      columns: const <String>['payload_json'],
      where: 'game_id = ?',
      whereArgs: <Object>[gameId],
      orderBy: 'entry_key ASC',
    );
    return rows
        .map((row) => _codec.decode(row['payload_json']! as String))
        .toList(growable: false);
  }

  @override
  Future<PendingProgressEntry> upsertLocalPending({
    required String gameId,
    required ProgressEntry entry,
    DateTime? updatedAt,
  }) async {
    final db = await _localDatabase.database;
    final entryKey = _codec.entryKeyFor(entry);
    final timestamp = (updatedAt ?? _nowUtc()).toUtc();

    return db.transaction<PendingProgressEntry>((txn) async {
      final existingRows = await txn.query(
        LocalDatabase.localProgressTable,
        where: 'game_id = ? AND entry_key = ?',
        whereArgs: <Object>[gameId, entryKey],
        limit: 1,
      );

      if (existingRows.isEmpty) {
        await txn.insert(LocalDatabase.localProgressTable, <String, Object?>{
          'game_id': gameId,
          'entry_key': entryKey,
          'payload_json': _codec.encode(entry),
          'updated_at': timestamp.toIso8601String(),
          'sync_status': LocalDatabase.syncStatusPending,
        }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
        return PendingProgressEntry(
          gameId: gameId,
          entryKey: entryKey,
          entry: entry,
          updatedAt: timestamp,
        );
      }

      final existingRow = existingRows.single;
      final existingEntry = _codec.decode(
        existingRow['payload_json']! as String,
      );
      final comparison = _codec.compareExistingToIncoming(existingEntry, entry);

      if (comparison < 0) {
        await txn.update(
          LocalDatabase.localProgressTable,
          <String, Object?>{
            'payload_json': _codec.encode(entry),
            'updated_at': timestamp.toIso8601String(),
            'sync_status': LocalDatabase.syncStatusPending,
          },
          where: 'game_id = ? AND entry_key = ?',
          whereArgs: <Object>[gameId, entryKey],
        );
        return PendingProgressEntry(
          gameId: gameId,
          entryKey: entryKey,
          entry: entry,
          updatedAt: timestamp,
        );
      }

      return PendingProgressEntry(
        gameId: gameId,
        entryKey: entryKey,
        entry: existingEntry,
        updatedAt: DateTime.parse(existingRow['updated_at']! as String),
      );
    });
  }

  @override
  Future<List<PendingProgressEntry>> listPending() async {
    final db = await _localDatabase.database;
    final rows = await db.query(
      LocalDatabase.localProgressTable,
      where: 'sync_status = ?',
      whereArgs: const <Object>[LocalDatabase.syncStatusPending],
      orderBy: 'game_id ASC, entry_key ASC',
    );
    return rows
        .map(
          (row) => PendingProgressEntry(
            gameId: row['game_id']! as String,
            entryKey: row['entry_key']! as String,
            entry: _codec.decode(row['payload_json']! as String),
            updatedAt: DateTime.parse(row['updated_at']! as String),
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<void> markSynced({
    required String gameId,
    required Iterable<String> entryKeys,
  }) async {
    final keys = entryKeys.toList(growable: false);
    if (keys.isEmpty) return;

    final db = await _localDatabase.database;
    await db.transaction((txn) async {
      for (final key in keys) {
        await txn.update(
          LocalDatabase.localProgressTable,
          const <String, Object?>{
            'sync_status': LocalDatabase.syncStatusSynced,
          },
          where: 'game_id = ? AND entry_key = ?',
          whereArgs: <Object>[gameId, key],
        );
      }
    });
  }

  @override
  Future<void> mergeRemoteEntry({
    required String gameId,
    required ProgressEntry entry,
    DateTime? updatedAt,
  }) async {
    final db = await _localDatabase.database;
    final entryKey = _codec.entryKeyFor(entry);
    final timestamp = (updatedAt ?? _nowUtc()).toUtc();

    await db.transaction((txn) async {
      final existingRows = await txn.query(
        LocalDatabase.localProgressTable,
        where: 'game_id = ? AND entry_key = ?',
        whereArgs: <Object>[gameId, entryKey],
        limit: 1,
      );

      if (existingRows.isEmpty) {
        await txn.insert(LocalDatabase.localProgressTable, <String, Object?>{
          'game_id': gameId,
          'entry_key': entryKey,
          'payload_json': _codec.encode(entry),
          'updated_at': timestamp.toIso8601String(),
          'sync_status': LocalDatabase.syncStatusSynced,
        }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
        return;
      }

      final existingRow = existingRows.single;
      final existingEntry = _codec.decode(
        existingRow['payload_json']! as String,
      );
      final comparison = _codec.compareExistingToIncoming(existingEntry, entry);

      if (comparison < 0) {
        await txn.update(
          LocalDatabase.localProgressTable,
          <String, Object?>{
            'payload_json': _codec.encode(entry),
            'updated_at': timestamp.toIso8601String(),
            'sync_status': LocalDatabase.syncStatusSynced,
          },
          where: 'game_id = ? AND entry_key = ?',
          whereArgs: <Object>[gameId, entryKey],
        );
      } else if (comparison == 0) {
        await txn.update(
          LocalDatabase.localProgressTable,
          const <String, Object?>{
            'sync_status': LocalDatabase.syncStatusSynced,
          },
          where: 'game_id = ? AND entry_key = ?',
          whereArgs: <Object>[gameId, entryKey],
        );
      } else {
        // Local record is strictly better than remote: preserve it and keep pending.
        await txn.update(
          LocalDatabase.localProgressTable,
          const <String, Object?>{
            'sync_status': LocalDatabase.syncStatusPending,
          },
          where: 'game_id = ? AND entry_key = ?',
          whereArgs: <Object>[gameId, entryKey],
        );
      }
    });
  }
}
