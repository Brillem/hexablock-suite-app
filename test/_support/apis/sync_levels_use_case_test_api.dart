import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/dtos/level_sync_dtos.dart';
import 'package:hexablock_suite/application/ports/i_api_client.dart';
import 'package:hexablock_suite/application/use_cases/sync_levels_use_case.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../fakes/fake_level_remote_gateway.dart';
import '../fakes/in_memory_local_level_cache.dart';

/// Testing API driving [SyncLevelsUseCase] with in-memory cache and gateway doubles.
final class SyncLevelsUseCaseTestApi {
  final InMemoryLocalLevelCache _cache = InMemoryLocalLevelCache();
  final FakeLevelRemoteGateway _gateway = FakeLevelRemoteGateway();
  late final SyncLevelsUseCase _sut = SyncLevelsUseCase(
    cache: _cache,
    remoteGateway: _gateway,
  );

  late SyncLevelsResultDto _result;

  // --- GIVEN ---

  SyncLevelsUseCaseTestApi givenEmptyLocalCache() => this;

  Future<SyncLevelsUseCaseTestApi> givenCachedLevels(
    List<CachedLevelRecord> records,
  ) async {
    await _cache.upsertLevels(records);
    return this;
  }

  SyncLevelsUseCaseTestApi givenRemoteReturnsLevels(
    List<CachedLevelRecord> levels,
  ) {
    _gateway.stubLevels(levels);
    return this;
  }

  SyncLevelsUseCaseTestApi givenRemoteFailsWithNetworkError() {
    _gateway.failWith(ApiException.networkError());
    return this;
  }

  // --- WHEN ---

  Future<SyncLevelsUseCaseTestApi> whenSyncRunsForGame(String gameId) async {
    _result = await _sut.execute(gameId);
    return this;
  }

  Future<SyncLevelsUseCaseTestApi> whenSyncRunsForMode(HexaModes mode) async {
    _result = await _sut.executeForMode(mode);
    return this;
  }

  // --- THEN ---

  void thenSyncSucceededWithUpdatedCount({
    required String expectedGameId,
    required int expectedUpdatedCount,
  }) {
    expect(_result.gameId, expectedGameId);
    expect(_result.updatedCount, expectedUpdatedCount);
    expect(_result.skippedBecauseOffline, isFalse);
    expect(_result.hasError, isFalse);
  }

  void thenSyncDegradedOfflineWithoutThrowing(String expectedGameId) {
    expect(_result.gameId, expectedGameId);
    expect(_result.updatedCount, 0);
    expect(_result.skippedBecauseOffline, isTrue);
    expect(_result.hasError, isTrue);
  }

  void thenGatewayWasCalledWith({
    required String expectedGameId,
    required DateTime? expectedUpdatedSince,
  }) {
    expect(_gateway.fetchCalls, hasLength(1));
    expect(_gateway.fetchCalls.single.gameId, expectedGameId);
    expect(_gateway.fetchCalls.single.updatedSince, expectedUpdatedSince);
  }

  Future<void> thenCachedLevelIdsForGameEqual(
    String gameId,
    List<String> expectedOrderedIds,
  ) async {
    final levels = await _cache.readLevels(gameId);
    expect(levels.map((level) => level.levelId).toList(), expectedOrderedIds);
  }
}
