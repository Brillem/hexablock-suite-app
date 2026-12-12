import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/network/i_api_client.dart';
import 'package:hexablock_suite/adapters/repositories/in_memory_progress_repository.dart';
import 'package:hexablock_suite/application/dtos/sync_progress_dtos.dart';
import 'package:hexablock_suite/application/use_cases/sync_progress_use_case.dart';
import 'package:hexablock_suite/domain/progress/progress_entry.dart';
import 'package:hexablock_suite/infrastructure/hexa_suite_composition.dart';
import 'package:hexablock_suite/ui/auth/auth_controller.dart';

import '../fakes/fake_progress_remote_gateway.dart';
import '../fakes/in_memory_auth_repository.dart';
import '../fakes/in_memory_level_file_source.dart';
import '../fakes/in_memory_local_progress_store.dart';
import '../fakes/in_memory_token_storage.dart';
import '../mothers/auth_mother.dart';

/// Testing API driving [SyncProgressUseCase] with in-memory local, remote, and token doubles.
final class SyncProgressUseCaseTestApi {
  final InMemoryLocalProgressStore _localStore = InMemoryLocalProgressStore();
  final FakeProgressRemoteGateway _remoteGateway = FakeProgressRemoteGateway();
  final InMemoryTokenStorage _tokenStorage = InMemoryTokenStorage();
  late final SyncProgressUseCase _sut = SyncProgressUseCase(
    localStore: _localStore,
    remoteGateway: _remoteGateway,
    tokenStorage: _tokenStorage,
  );

  InMemoryAuthRepository _auth = InMemoryAuthRepository();
  late SyncProgressResultDto _result;
  SyncProgressResultDto? _lastControllerResult;

  // --- GIVEN ---

  SyncProgressUseCaseTestApi givenGuestPlayer() {
    _tokenStorage.deleteToken();
    return this;
  }

  Future<SyncProgressUseCaseTestApi> givenAuthenticatedPlayer(
    String token,
  ) async {
    _auth = InMemoryAuthRepository(
      initialSession: AuthMother.activeSession(token: token),
    );
    await _tokenStorage.writeToken(token);
    return this;
  }

  Future<void> givenStoredTokenWithoutSession(String token) async {
    _auth = InMemoryAuthRepository();
    await _tokenStorage.writeToken(token);
  }

  Future<SyncProgressUseCaseTestApi> givenLocalPendingEntry({
    required String gameId,
    required ProgressEntry entry,
  }) async {
    await _localStore.upsertLocalPending(gameId: gameId, entry: entry);
    return this;
  }

  SyncProgressUseCaseTestApi givenRemoteProgressRecords(
    List<RemoteGameProgressDto> records,
  ) {
    _remoteGateway.stubRemoteRecords(records);
    return this;
  }

  SyncProgressUseCaseTestApi givenRemotePushFailsWithNetworkError() {
    _remoteGateway.failPushWith(ApiException.networkError());
    return this;
  }

  // --- WHEN ---

  Future<SyncProgressUseCaseTestApi> whenSyncIsExecuted() async {
    _result = await _sut.execute();
    return this;
  }

  Future<void> whenSyncIsRequestedFromTheController() async {
    final suite = HexaSuiteComposition(
      levelFiles: InMemoryLevelFileSource(levels: const {}, indexFile: '{}'),
      progress: InMemoryProgressRepository(),
      auth: _auth,
      syncProgress: _sut,
    );
    final controller = AuthController(
      login: suite.login,
      register: suite.register,
      logout: suite.logout,
      restoreSession: suite.restoreSession,
      syncProgress: suite.syncProgress,
      initialSession: _auth.activeSession,
    );
    try {
      _result = (await controller.syncProgressNow())!;
      _lastControllerResult = controller.lastSyncResult;
    } finally {
      controller.dispose();
    }
  }

  // --- THEN ---

  void thenControllerRecordedTheSyncResult() {
    expect(_lastControllerResult, same(_result));
  }

  void thenSyncWasSkippedWithoutNetworkCalls() {
    expect(_result.skippedBecauseOfflineOrGuest, isTrue);
    expect(_result.pushedCount, 0);
    expect(_result.pulledCount, 0);
    expect(_result.hasError, isFalse);
    expect(_remoteGateway.pushedBatches, isEmpty);
    expect(_remoteGateway.fetchAllCallCount, 0);
  }

  void thenSyncCompletedWithCounts({
    required int expectedPushed,
    required int expectedPulled,
  }) {
    expect(_result.hasError, isFalse, reason: _result.errorMessage);
    expect(_result.skippedBecauseOfflineOrGuest, isFalse);
    expect(_result.pushedCount, expectedPushed);
    expect(_result.pulledCount, expectedPulled);
  }

  void thenBatchesWerePushedForGames(Set<String> expectedGameIds) {
    expect(
      _remoteGateway.pushedBatches.map((batch) => batch.gameId).toSet(),
      expectedGameIds,
    );
  }

  Future<void> thenAllPendingEntriesAreCleared() async {
    expect(await _localStore.listPending(), isEmpty);
  }

  Future<void> thenPendingEntriesCountEquals(int expectedCount) async {
    expect(await _localStore.listPending(), hasLength(expectedCount));
  }

  Future<void> thenLocalScoreEquals(String gameId, int expectedPoints) async {
    final entries = await _localStore.readAllForGame(gameId);
    final score = entries.whereType<ScoreEntry>().single;
    expect(score.points, expectedPoints);
  }

  Future<void> thenLocalFitStarsEqual({
    required int levelId,
    required int expectedStars,
  }) async {
    final entries = await _localStore.readAllForGame('fit');
    final rated = entries.whereType<LevelRated>().singleWhere(
      (entry) => entry.levelId.id == levelId,
    );
    expect(rated.stars, expectedStars);
  }

  Future<void> thenLocalSortBestMovesEqual({
    required int levelId,
    required int expectedMoves,
  }) async {
    final entries = await _localStore.readAllForGame('sort');
    final completed = entries.whereType<LevelCompleted>().singleWhere(
      (entry) => entry.levelId.id == levelId,
    );
    expect(completed.moves, expectedMoves);
  }

  void thenSyncReportedOfflineFailureWithoutThrowing() {
    expect(_result.hasError, isTrue);
    expect(_result.skippedBecauseOfflineOrGuest, isTrue);
    expect(_result.pushedCount, 0);
  }
}
