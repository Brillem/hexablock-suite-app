import 'package:sqflite/sqflite.dart' as sqflite;

import '../../application/ports/i_tutorial_progress_store.dart';
import '../../infrastructure/storage/local_database.dart';

/// SQLite-backed [ITutorialProgressStore] over the `tutorial_progress` table.
///
/// Rows are keyed by the open tutorial id, so new tutorials need no schema
/// change.
final class SqliteTutorialStore implements ITutorialProgressStore {
  SqliteTutorialStore({required this._localDatabase, this._clock});

  final LocalDatabase _localDatabase;
  final DateTime Function()? _clock;

  @override
  Future<bool> hasSeen(String tutorialId) async {
    final db = await _localDatabase.database;
    final rows = await db.query(
      LocalDatabase.tutorialProgressTable,
      columns: const <String>['tutorial_id'],
      where: 'tutorial_id = ?',
      whereArgs: <Object>[tutorialId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  @override
  Future<void> markSeen(String tutorialId) async {
    final db = await _localDatabase.database;
    final seenAt = (_clock?.call() ?? DateTime.now()).toUtc();
    await db.insert(LocalDatabase.tutorialProgressTable, <String, Object?>{
      'tutorial_id': tutorialId,
      'seen_at': seenAt.toIso8601String(),
    }, conflictAlgorithm: sqflite.ConflictAlgorithm.ignore);
  }
}
