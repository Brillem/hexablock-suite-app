import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/levels/json_level_repository.dart';
import 'package:hexablock_suite/adapters/levels/offline_first_level_repository.dart';
import 'package:hexablock_suite/application/dtos/level_dtos.dart';
import 'package:hexablock_suite/application/dtos/level_sync_dtos.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';
import 'package:hexablock_suite/domain/game/level_id.dart';

import '../fakes/in_memory_level_file_source.dart';
import '../fakes/in_memory_local_level_cache.dart';
import '../mothers/level_file_mother.dart';

/// Testing API driving [OfflineFirstLevelRepository] with bundled asset fixtures
/// and [InMemoryLocalLevelCache].
final class OfflineFirstLevelRepositoryTestApi {
  final InMemoryLocalLevelCache _cache = InMemoryLocalLevelCache();
  late final OfflineFirstLevelRepository _sut = OfflineFirstLevelRepository(
    fallback: JsonLevelRepository(
      InMemoryLevelFileSource(
        levels: <LevelID, String>{
          const LevelID(HexaModes.hexaFit, LevelFileMother.fitDominoLevelId):
              LevelFileMother.fitDominoLevel(),
          const LevelID(HexaModes.hexaFit, LevelFileMother.fitTwoDominoLevelId):
              LevelFileMother.fitTwoDominoLevel(),
          const LevelID(HexaModes.hexaSort, LevelFileMother.sortStarterLevelId):
              LevelFileMother.sortStarterLevel(),
        },
        indexFile: LevelFileMother.index(),
      ),
    ),
    cache: _cache,
  );

  List<LevelID>? _listedLevels;
  LevelDto<Object>? _loadedLevel;

  // --- GIVEN ---

  OfflineFirstLevelRepositoryTestApi givenEmptyLevelCache() => this;

  Future<OfflineFirstLevelRepositoryTestApi> givenCachedLevels(
    List<CachedLevelRecord> records,
  ) async {
    await _cache.upsertLevels(records);
    return this;
  }

  // --- WHEN ---

  Future<OfflineFirstLevelRepositoryTestApi> whenLevelsAreListed(
    HexaModes mode,
  ) async {
    _listedLevels = await _sut.listLevels(mode);
    return this;
  }

  Future<OfflineFirstLevelRepositoryTestApi> whenLevelIsLoaded(
    LevelID levelId,
  ) async {
    _loadedLevel = await _sut.load(levelId);
    return this;
  }

  // --- THEN ---

  void thenListedLevelIdsEqual(List<int> expectedIds) {
    expect(_listedLevels!.map((id) => id.id).toList(), expectedIds);
  }

  void thenLoadedFitMaxMovesEqual(List<int> expectedMaxMoves) {
    final details = _loadedLevel!.details as FitLevelDetailsDto;
    expect(details.maxMoves, expectedMaxMoves);
  }

  void thenLoadedLevelIdEquals(LevelID expectedLevelId) {
    expect(_loadedLevel!.levelId, expectedLevelId);
  }
}
