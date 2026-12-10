import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/progress/hybrid_progress_repository.dart';
import 'package:hexablock_suite/application/ports/i_api_client.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';
import 'package:hexablock_suite/domain/progress/progress_entry.dart';

import '../fakes/fake_progress_remote_gateway.dart';
import '../fakes/in_memory_local_progress_store.dart';
import '../fakes/in_memory_token_storage.dart';

/// Testing API driving [HybridProgressRepository] with in-memory local, remote, and token doubles.
final class HybridProgressRepositoryTestApi {
  final InMemoryLocalProgressStore _localStore = InMemoryLocalProgressStore();
  final FakeProgressRemoteGateway _remoteGateway = FakeProgressRemoteGateway();
  final InMemoryTokenStorage _tokenStorage = InMemoryTokenStorage();
  late final HybridProgressRepository _sut = HybridProgressRepository(
    localStore: _localStore,
    remoteGateway: _remoteGateway,
    tokenStorage: _tokenStorage,
  );

  ProgressInfo? _loadedProgress;

  // --- GIVEN ---

  HybridProgressRepositoryTestApi givenGuestOfflineSession() {
    _tokenStorage.deleteToken();
    return this;
  }

  Future<HybridProgressRepositoryTestApi> givenAuthenticatedOnlineSession(
    String token,
  ) async {
    await _tokenStorage.writeToken(token);
    return this;
  }

  Future<HybridProgressRepositoryTestApi> givenAuthenticatedOfflineSession(
    String token,
  ) async {
    await _tokenStorage.writeToken(token);
    _remoteGateway.failPushWith(ApiException.networkError());
    return this;
  }

  // --- WHEN ---

  Future<HybridProgressRepositoryTestApi> whenProgressIsSavedAndLoaded({
    required HexaModes mode,
    required ProgressEntry entry,
  }) async {
    await _sut.save('local', mode, entry);
    _loadedProgress = await _sut.load('local', mode);
    return this;
  }

  // --- THEN ---

  void thenLoadedScoreEquals(int expectedPoints) {
    final score = _loadedProgress!.entries.whereType<ScoreEntry>().single;
    expect(score.points, expectedPoints);
  }

  void thenLoadedFitStarsEqual({
    required int levelId,
    required int expectedStars,
  }) {
    final rated = _loadedProgress!.entries.whereType<LevelRated>().singleWhere(
      (entry) => entry.levelId.id == levelId,
    );
    expect(rated.stars, expectedStars);
  }

  void thenNoRemotePushOccurred() {
    expect(_remoteGateway.pushedBatches, isEmpty);
  }

  void thenRemotePushOccurredForGame(String expectedGameId) {
    expect(_remoteGateway.pushedBatches, hasLength(1));
    expect(_remoteGateway.pushedBatches.single.gameId, expectedGameId);
  }

  void thenLocalEntrySyncPendingStateIs({
    required String gameId,
    required String entryKey,
    required bool expectedPending,
  }) {
    expect(_localStore.isEntryPending(gameId, entryKey), expectedPending);
  }
}
