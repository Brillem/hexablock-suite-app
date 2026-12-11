import 'package:sqflite/sqflite.dart' as sqflite;

import '../../application/dtos/saved_game_dtos.dart';
import '../../application/ports/i_saved_game_store.dart';
import '../../domain/game/hexa_modes.dart';
import '../../infrastructure/storage/local_database.dart';
import 'saved_game_codec.dart';

/// SQLite-backed [ISavedGameStore] over the `saved_games` table, one row per
/// mode name.
///
/// A row that no longer decodes reads as no saved game and is removed.
final class SqliteSavedGameStore implements ISavedGameStore {
  SqliteSavedGameStore({
    required this._localDatabase,
    this._codec = const SavedGameCodec(),
    this._clock,
  });

  final LocalDatabase _localDatabase;
  final SavedGameCodec _codec;
  final DateTime Function()? _clock;

  @override
  Future<void> save(SavedGameDto game) async {
    final db = await _localDatabase.database;
    final updatedAt = (_clock?.call() ?? DateTime.now()).toUtc();
    await db.insert(LocalDatabase.savedGamesTable, <String, Object?>{
      'mode': game.mode.name,
      'payload_json': _codec.encode(game),
      'updated_at': updatedAt.toIso8601String(),
    }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
  }

  @override
  Future<SavedGameDto?> load(HexaModes mode) async {
    final db = await _localDatabase.database;
    final rows = await db.query(
      LocalDatabase.savedGamesTable,
      columns: const <String>['payload_json'],
      where: 'mode = ?',
      whereArgs: <Object>[mode.name],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    try {
      return _codec.decode(rows.single['payload_json']! as String);
    } on FormatException {
      await clear(mode);
      return null;
    }
  }

  @override
  Future<void> clear(HexaModes mode) async {
    final db = await _localDatabase.database;
    await db.delete(
      LocalDatabase.savedGamesTable,
      where: 'mode = ?',
      whereArgs: <Object>[mode.name],
    );
  }
}
