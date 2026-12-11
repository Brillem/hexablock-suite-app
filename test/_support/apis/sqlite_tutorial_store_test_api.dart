import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/tutorials/sqlite_tutorial_store.dart';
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
    String tutorialId,
  ) async {
    await _sut.markSeen(tutorialId);
    return this;
  }

  // --- WHEN ---

  Future<SqliteTutorialStoreTestApi> whenTheTutorialIsMarkedSeen(
    String tutorialId,
  ) async {
    await _sut.markSeen(tutorialId);
    return this;
  }

  Future<SqliteTutorialStoreTestApi> whenTheAppRestarts() async {
    await _localDatabase.close();
    _open();
    return this;
  }

  // --- THEN ---

  Future<void> thenTheTutorialWasSeen(String tutorialId) async {
    expect(await _sut.hasSeen(tutorialId), isTrue);
  }

  Future<void> thenTheTutorialWasNotSeen(String tutorialId) async {
    expect(await _sut.hasSeen(tutorialId), isFalse);
  }

  Future<void> dispose() async {
    await _localDatabase.close();
    if (_directory.existsSync()) _directory.deleteSync(recursive: true);
  }
}
