import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/saved_games/saved_game_codec.dart';
import 'package:hexablock_suite/adapters/saved_games/sqlite_saved_game_store.dart';
import 'package:hexablock_suite/application/dtos/saved_game_dtos.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';
import 'package:hexablock_suite/infrastructure/storage/local_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Testing API driving [SqliteSavedGameStore] against a file-backed FFI
/// SQLite database, so a test can close it and open it again like a restart.
final class SqliteSavedGameStoreTestApi {
  static bool _ffiInitialized = false;

  late Directory _directory;
  late LocalDatabase _localDatabase;
  late SqliteSavedGameStore _sut;
  final _codec = const SavedGameCodec();

  static void _ensureFfiInitialized() {
    if (!_ffiInitialized) {
      sqfliteFfiInit();
      _ffiInitialized = true;
    }
  }

  void _open() {
    _localDatabase = LocalDatabase(
      databaseFactory: databaseFactoryFfi,
      databasePath: p.join(
        _directory.path,
        LocalDatabase.defaultDatabaseFileName,
      ),
    );
    _sut = SqliteSavedGameStore(localDatabase: _localDatabase);
  }

  // --- GIVEN ---

  SqliteSavedGameStoreTestApi givenAFreshInstall() {
    _ensureFfiInitialized();
    _directory = Directory.systemTemp.createTempSync('hexa_saved_games_');
    _open();
    return this;
  }

  Future<SqliteSavedGameStoreTestApi> givenASavedGame(SavedGameDto game) async {
    await _sut.save(game);
    return this;
  }

  Future<SqliteSavedGameStoreTestApi> givenAnUnreadableSavedGameRow(
    HexaModes mode,
  ) async {
    final db = await _localDatabase.database;
    await db.insert(LocalDatabase.savedGamesTable, <String, Object?>{
      'mode': mode.name,
      'payload_json': '{"mode":"${mode.name}","steps":"not a list"}',
      'updated_at': '2026-12-10T12:00:00Z',
    });
    return this;
  }

  // --- WHEN ---

  Future<void> givenJournalsWrittenByTheTeamVersion() async {
    final payloads = jsonDecode(
      await File('test/adapters/saved_games/journals_760cb49.json')
          .readAsString(),
    ) as List;
    final db = await _localDatabase.database;
    for (final payload in payloads.cast<Map<String, Object?>>()) {
      await db.insert(LocalDatabase.savedGamesTable, {
        'mode': payload['mode'],
        'payload_json': jsonEncode(payload),
        'updated_at': '2026-12-10T12:00:00Z',
      });
    }
  }

  Future<SqliteSavedGameStoreTestApi> whenAGameIsSaved(
    SavedGameDto game,
  ) async {
    await _sut.save(game);
    return this;
  }

  Future<SqliteSavedGameStoreTestApi> whenTheSavedGameIsCleared(
    HexaModes mode,
  ) async {
    await _sut.clear(mode);
    return this;
  }

  Future<SqliteSavedGameStoreTestApi> whenTheAppRestarts() async {
    await _localDatabase.close();
    _open();
    return this;
  }

  // --- THEN ---

  /// Compares through the codec, which writes every field of the game.
  Future<void> thenTheSavedGameEquals(SavedGameDto expected) async {
    final loaded = await _sut.load(expected.mode);
    expect(loaded, isNotNull, reason: 'no saved game for ${expected.mode}');
    expect(_codec.encode(loaded!), _codec.encode(expected));
  }

  Future<void> thenThereIsNoSavedGameFor(HexaModes mode) async {
    expect(await _sut.load(mode), isNull);
  }

  Future<void> dispose() async {
    await _localDatabase.close();
    if (_directory.existsSync()) _directory.deleteSync(recursive: true);
  }
}
