import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/levels/json_level_repository.dart';
import 'package:hexablock_suite/adapters/levels/offline_first_level_file_source.dart';
import 'package:hexablock_suite/application/dtos/level_dtos.dart';
import 'package:hexablock_suite/application/dtos/level_sync_dtos.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';
import 'package:hexablock_suite/domain/game/level_id.dart';

import '../fakes/in_memory_level_file_source.dart';
import '../fakes/in_memory_local_level_cache.dart';
import '../mothers/level_file_mother.dart';

/// Testing API driving [OfflineFirstLevelFileSource] with bundled asset fixtures
/// and [InMemoryLocalLevelCache].
final class OfflineFirstLevelFileSourceTestApi {
  final InMemoryLocalLevelCache _cache = InMemoryLocalLevelCache();
  late final OfflineFirstLevelFileSource _sut = OfflineFirstLevelFileSource(
    fallback: InMemoryLevelFileSource(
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
    cache: _cache,
  );

  List<LevelID>? _listedLevels;
  LevelDto? _loadedLevel;

  // --- GIVEN ---

  OfflineFirstLevelFileSourceTestApi givenEmptyLevelCache() => this;

  Future<OfflineFirstLevelFileSourceTestApi> givenCachedLevels(
    List<CachedLevelRecord> records,
  ) async {
    await _cache.upsertLevels(records);
    return this;
  }

  // --- WHEN ---

  Future<OfflineFirstLevelFileSourceTestApi> whenLevelsAreListed(
    HexaModes mode,
  ) async {
    _listedLevels = await JsonLevelCatalog(_sut).listLevels(mode);
    return this;
  }

  Future<OfflineFirstLevelFileSourceTestApi> whenFitLevelIsLoaded(
    LevelID levelId,
  ) async {
    _loadedLevel = await JsonLevelRepository(_sut).load(levelId);
    return this;
  }

  Future<void> whenSortLevelIsLoaded(LevelID levelId) async {
    _loadedLevel = await JsonLevelRepository(_sut).load(levelId);
  }

  void thenLoadedSortGoalEquals(int target) {
    expect((_loadedLevel! as SortLevelDto).goalsTarget, target);
  }

  // --- THEN ---

  void thenListedLevelIdsEqual(List<int> expectedIds) {
    expect(_listedLevels!.map((id) => id.id).toList(), expectedIds);
  }

  void thenLoadedFitMaxMovesEqual(List<int> expectedMaxMoves) {
    expect((_loadedLevel! as FitLevelDto).maxMoves, expectedMaxMoves);
  }

  void thenLoadedLevelIdEquals(LevelID expectedLevelId) {
    expect(_loadedLevel!.levelId, expectedLevelId);
  }
}
