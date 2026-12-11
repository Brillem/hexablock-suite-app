import 'package:sqflite/sqflite.dart' as sqflite;

import '../../application/ports/i_tutorial_progress_store.dart';
import '../../domain/game/hexa_modes.dart';
import '../../infrastructure/storage/local_database.dart';

/// SQLite-backed [ITutorialProgressStore] over the `tutorial_progress` table.
///
/// Rows are keyed by the mode name, so a new mode needs no schema change.
final class SqliteTutorialStore implements ITutorialProgressStore {
  SqliteTutorialStore({required this._localDatabase, this._clock});

  final LocalDatabase _localDatabase;
  final DateTime Function()? _clock;

  @override
  Future<bool> wasSeen(HexaModes mode) async {
    final db = await _localDatabase.database;
    final rows = await db.query(
      LocalDatabase.tutorialProgressTable,
      columns: const <String>['mode'],
      where: 'mode = ?',
      whereArgs: <Object>[mode.name],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  @override
  Future<void> markSeen(HexaModes mode) async {
    final db = await _localDatabase.database;
    final seenAt = (_clock?.call() ?? DateTime.now()).toUtc();
    await db.insert(LocalDatabase.tutorialProgressTable, <String, Object?>{
      'mode': mode.name,
      'seen_at': seenAt.toIso8601String(),
    }, conflictAlgorithm: sqflite.ConflictAlgorithm.ignore);
  }
}
