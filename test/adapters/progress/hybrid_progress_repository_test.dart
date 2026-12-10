import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../../_support/apis/hybrid_progress_repository_test_api.dart';
import '../../_support/mothers/progress_sync_mother.dart';

void main() {
  group('HybridProgressRepository', () {
    test('should_save_locally_as_pending_without_remote_calls_when_player_is_guest', () async {
      // Arrange
      final api = HybridProgressRepositoryTestApi().givenGuestOfflineSession();

      // Act
      await api.whenProgressIsSavedAndLoaded(
        mode: HexaModes.hexaLine,
        entry: ProgressSyncMother.linesScore(1450),
      );

      // Assert
      api
        ..thenLoadedScoreEquals(1450)
        ..thenNoRemotePushOccurred()
        ..thenLocalEntrySyncPendingStateIs(
          gameId: 'lines',
          entryKey: 'score',
          expectedPending: true,
        );
    });

    test(
      'should_push_immediately_and_mark_synced_when_authenticated_and_online',
      () async {
        // Arrange
        final api = await HybridProgressRepositoryTestApi()
            .givenAuthenticatedOnlineSession(ProgressSyncMother.sampleToken);

        // Act
        await api.whenProgressIsSavedAndLoaded(
          mode: HexaModes.hexaFit,
          entry: ProgressSyncMother.fitLevelStars(levelId: 3, stars: 3),
        );

        // Assert
        api
          ..thenLoadedFitStarsEqual(levelId: 3, expectedStars: 3)
          ..thenRemotePushOccurredForGame('fit')
          ..thenLocalEntrySyncPendingStateIs(
            gameId: 'fit',
            entryKey: 'level:3',
            expectedPending: false,
          );
      },
    );

    test('should_keep_local_entry_pending_without_throwing_when_remote_push_fails_offline', () async {
      // Arrange
      final api = await HybridProgressRepositoryTestApi()
          .givenAuthenticatedOfflineSession(ProgressSyncMother.sampleToken);

      // Act
      await api.whenProgressIsSavedAndLoaded(
        mode: HexaModes.hexaMerge,
        entry: ProgressSyncMother.mergeScore(2048),
      );

      // Assert
      api
        ..thenLoadedScoreEquals(2048)
        ..thenNoRemotePushOccurred()
        ..thenLocalEntrySyncPendingStateIs(
          gameId: 'merge',
          entryKey: 'score',
          expectedPending: true,
        );
    });
  });
}
