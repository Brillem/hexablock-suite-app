import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/dtos/sync_progress_dtos.dart';

import '../_support/apis/sync_progress_use_case_test_api.dart';
import '../_support/mothers/progress_sync_mother.dart';

void main() {
  group('SyncProgressUseCase', () {
    test(
      'should_keep_pending_progress_when_a_stored_token_has_no_active_session',
      () async {
        // Given
        final api = SyncProgressUseCaseTestApi();
        await api.givenStoredTokenWithoutSession(
          ProgressSyncMother.sampleToken,
        );
        await api.givenLocalPendingEntry(
          gameId: 'lines',
          entry: ProgressSyncMother.linesScore(1500),
        );

        // When
        await api.whenSyncIsRequestedFromTheController();

        // Then
        api
          ..thenControllerRecordedTheSyncResult()
          ..thenSyncWasSkippedWithoutNetworkCalls();
        await api.thenPendingEntriesCountEquals(1);
      },
    );

    test(
      'should_send_pending_progress_when_the_session_authorizes_sync',
      () async {
        // Given
        final api = SyncProgressUseCaseTestApi();
        await api.givenAuthenticatedPlayer(ProgressSyncMother.sampleToken);
        await api.givenLocalPendingEntry(
          gameId: 'lines',
          entry: ProgressSyncMother.linesScore(1500),
        );

        // When
        await api.whenSyncIsRequestedFromTheController();

        // Then
        api
          ..thenControllerRecordedTheSyncResult()
          ..thenSyncCompletedWithCounts(expectedPushed: 1, expectedPulled: 0)
          ..thenBatchesWerePushedForGames({'lines'});
        await api.thenAllPendingEntriesAreCleared();
      },
    );

    test(
      'should_skip_sync_without_network_calls_when_player_is_guest',
      () async {
        // Arrange
        final api = await SyncProgressUseCaseTestApi()
            .givenGuestPlayer()
            .givenLocalPendingEntry(
              gameId: 'lines',
              entry: ProgressSyncMother.linesScore(1500),
            );

        // Act
        await api.whenSyncIsExecuted();

        // Assert
        api.thenSyncWasSkippedWithoutNetworkCalls();
        await api.thenPendingEntriesCountEquals(1);
      },
    );

    test('should_push_pending_entries_grouped_by_game_id_and_mark_synced_when_authenticated', () async {
      // Arrange
      final api = SyncProgressUseCaseTestApi();
      await api.givenAuthenticatedPlayer(ProgressSyncMother.sampleToken);
      await api.givenLocalPendingEntry(
        gameId: 'lines',
        entry: ProgressSyncMother.linesScore(2100),
      );
      await api.givenLocalPendingEntry(
        gameId: 'fit',
        entry: ProgressSyncMother.fitLevelStars(levelId: 1, stars: 3),
      );
      await api.givenLocalPendingEntry(
        gameId: 'fit',
        entry: ProgressSyncMother.fitLevelStars(levelId: 2, stars: 2),
      );
      api.givenRemoteProgressRecords(const <RemoteGameProgressDto>[]);

      // Act
      await api.whenSyncIsExecuted();

      // Assert
      api
        ..thenSyncCompletedWithCounts(expectedPushed: 3, expectedPulled: 0)
        ..thenBatchesWerePushedForGames(<String>{'lines', 'fit'});
      await api.thenAllPendingEntriesAreCleared();
    });

    test('should_merge_remote_progress_without_downgrading_better_local_records_when_pulling', () async {
      // Arrange
      final api = SyncProgressUseCaseTestApi();
      await api.givenAuthenticatedPlayer(ProgressSyncMother.sampleToken);
      await api.givenLocalPendingEntry(
        gameId: 'lines',
        entry: ProgressSyncMother.linesScore(3200),
      );
      await api.givenLocalPendingEntry(
        gameId: 'sort',
        entry: ProgressSyncMother.sortLevelMoves(levelId: 1, moves: 14),
      );
      api.givenRemoteProgressRecords(<RemoteGameProgressDto>[
        ProgressSyncMother.remoteScoreRecord(gameId: 'lines', bestScore: 1800),
        ProgressSyncMother.remoteFitRecord(starsByLevel: <int, int>{1: 3}),
        ProgressSyncMother.remoteSortRecord(movesByLevel: <int, int>{1: 9}),
      ]);

      // Act
      await api.whenSyncIsExecuted();

      // Assert
      api.thenSyncCompletedWithCounts(expectedPushed: 2, expectedPulled: 3);
      await api.thenLocalScoreEquals('lines', 3200);
      await api.thenLocalFitStarsEqual(levelId: 1, expectedStars: 3);
      await api.thenLocalSortBestMovesEqual(levelId: 1, expectedMoves: 9);
    });

    test('should_preserve_pending_entries_and_return_error_result_when_network_fails', () async {
      // Arrange
      final api = SyncProgressUseCaseTestApi();
      await api.givenAuthenticatedPlayer(ProgressSyncMother.sampleToken);
      await api.givenLocalPendingEntry(
        gameId: 'merge',
        entry: ProgressSyncMother.mergeScore(4096),
      );
      api.givenRemotePushFailsWithNetworkError();

      // Act
      await api.whenSyncIsExecuted();

      // Assert
      api.thenSyncReportedOfflineFailureWithoutThrowing();
      await api.thenPendingEntriesCountEquals(1);
      await api.thenLocalScoreEquals('merge', 4096);
    });
  });
}
