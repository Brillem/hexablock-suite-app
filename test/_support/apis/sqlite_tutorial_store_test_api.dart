import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/tutorials/sqlite_tutorial_store.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';
import 'package:hexablock_suite/infrastructure/storage/local_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Testing API driving [SqliteTutorialStore] against a file-backed FFI SQLite
/// database, so a test can close it and open it again like an app restart.
final class SqliteTutorialStoreTestApi {
  static bool _ffiInitialized = false;

  late Directory _directory;
  late String _databasePath;
  late LocalDatabase _localDatabase;
  late SqliteTutorialStore _sut;

  static void _ensureFfiInitialized() {
    if (!_ffiInitialized) {
      sqfliteFfiInit();
      _ffiInitialized = true;
    }
  }

  void _open() {
    _localDatabase = LocalDatabase(
      databaseFactory: databaseFactoryFfi,
      databasePath: _databasePath,
    );
    _sut = SqliteTutorialStore(localDatabase: _localDatabase);
  }

  // --- GIVEN ---

  SqliteTutorialStoreTestApi givenAFreshInstall() {
    _ensureFfiInitialized();
    _directory = Directory.systemTemp.createTempSync('hexa_tutorials_');
    _databasePath = p.join(_directory.path, 'hexablock_suite.db');
    _open();
    return this;
  }

  Future<SqliteTutorialStoreTestApi> givenTheTutorialWasSeen(
    HexaModes mode,
  ) async {
    await _sut.markSeen(mode);
    return this;
  }

  // --- WHEN ---

  Future<SqliteTutorialStoreTestApi> whenTheTutorialIsMarkedSeen(
    HexaModes mode,
  ) async {
    await _sut.markSeen(mode);
    return this;
  }

  Future<SqliteTutorialStoreTestApi> whenTheAppRestarts() async {
    await _localDatabase.close();
    _open();
    return this;
  }

  // --- THEN ---

  Future<void> thenTheTutorialWasSeen(HexaModes mode) async {
    expect(await _sut.wasSeen(mode), isTrue);
  }

  Future<void> thenTheTutorialWasNotSeen(HexaModes mode) async {
    expect(await _sut.wasSeen(mode), isFalse);
  }

  Future<void> dispose() async {
    await _localDatabase.close();
    if (_directory.existsSync()) _directory.deleteSync(recursive: true);
  }
}
