import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/dtos/level_sync_dtos.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../_support/apis/sync_levels_use_case_test_api.dart';
import '../_support/mothers/level_sync_mother.dart';

void main() {
  group('SyncLevelsUseCase', () {
    test('should_fetch_all_levels_without_updated_since_and_cache_them_when_cache_is_empty', () async {
      // Arrange
      final api = SyncLevelsUseCaseTestApi()
          .givenEmptyLocalCache()
          .givenRemoteReturnsLevels(<CachedLevelRecord>[
            LevelSyncMother.fitCachedRecord(
              levelId: 1,
              order: 1,
              updatedAt: LevelSyncMother.t1,
            ),
            LevelSyncMother.fitCachedRecord(
              levelId: 16,
              order: 16,
              updatedAt: LevelSyncMother.t2,
            ),
          ]);

      // Act
      await api.whenSyncRunsForGame('fit');

      // Assert
      api
        ..thenSyncSucceededWithUpdatedCount(
          expectedGameId: 'fit',
          expectedUpdatedCount: 2,
        )
        ..thenGatewayWasCalledWith(
          expectedGameId: 'fit',
          expectedUpdatedSince: null,
        );
      await api.thenCachedLevelIdsForGameEqual('fit', <String>['1', '16']);
    });

    test('should_pass_latest_cached_updated_at_and_upsert_delta_when_cache_is_populated', () async {
      // Arrange
      final api = await SyncLevelsUseCaseTestApi().givenCachedLevels(
        <CachedLevelRecord>[
          LevelSyncMother.fitCachedRecord(
            levelId: 1,
            order: 1,
            updatedAt: LevelSyncMother.t1,
          ),
          LevelSyncMother.fitCachedRecord(
            levelId: 2,
            order: 2,
            updatedAt: LevelSyncMother.t2,
          ),
        ],
      );
      api.givenRemoteReturnsLevels(<CachedLevelRecord>[
        LevelSyncMother.fitCachedRecord(
          levelId: 16,
          order: 16,
          updatedAt: LevelSyncMother.t3,
        ),
      ]);

      // Act
      await api.whenSyncRunsForGame('fit');

      // Assert
      api
        ..thenSyncSucceededWithUpdatedCount(
          expectedGameId: 'fit',
          expectedUpdatedCount: 1,
        )
        ..thenGatewayWasCalledWith(
          expectedGameId: 'fit',
          expectedUpdatedSince: LevelSyncMother.t2,
        );
      await api.thenCachedLevelIdsForGameEqual('fit', <String>['1', '2', '16']);
    });

    test('should_return_zero_updates_and_preserve_cache_when_server_returns_empty_list', () async {
      // Arrange
      final api = await SyncLevelsUseCaseTestApi().givenCachedLevels(
        <CachedLevelRecord>[
          LevelSyncMother.sortCachedRecord(
            levelId: 1,
            order: 1,
            updatedAt: LevelSyncMother.t2,
          ),
        ],
      );
      api.givenRemoteReturnsLevels(const <CachedLevelRecord>[]);

      // Act
      await api.whenSyncRunsForGame('sort');

      // Assert
      api
        ..thenSyncSucceededWithUpdatedCount(
          expectedGameId: 'sort',
          expectedUpdatedCount: 0,
        )
        ..thenGatewayWasCalledWith(
          expectedGameId: 'sort',
          expectedUpdatedSince: LevelSyncMother.t2,
        );
      await api.thenCachedLevelIdsForGameEqual('sort', <String>['1']);
    });

    test(
      'should_degrade_offline_and_preserve_cached_levels_when_network_fails',
      () async {
        // Arrange
        final api = await SyncLevelsUseCaseTestApi().givenCachedLevels(
          <CachedLevelRecord>[
            LevelSyncMother.fitCachedRecord(
              levelId: 1,
              order: 1,
              updatedAt: LevelSyncMother.t1,
            ),
          ],
        );
        api.givenRemoteFailsWithNetworkError();

        // Act
        await api.whenSyncRunsForGame('fit');

        // Assert
        api.thenSyncDegradedOfflineWithoutThrowing('fit');
        await api.thenCachedLevelIdsForGameEqual('fit', <String>['1']);
      },
    );

    test('should_sync_the_backend_game_id_of_a_level_mode', () async {
      // Arrange
      final api = SyncLevelsUseCaseTestApi()
          .givenEmptyLocalCache()
          .givenRemoteReturnsLevels(<CachedLevelRecord>[
            LevelSyncMother.fitCachedRecord(
              levelId: 1,
              order: 1,
              updatedAt: LevelSyncMother.t1,
            ),
          ]);

      // Act
      await api.whenSyncRunsForMode(HexaModes.hexaFit);

      // Assert
      api
        ..thenSyncSucceededWithUpdatedCount(
          expectedGameId: 'fit',
          expectedUpdatedCount: 1,
        )
        ..thenGatewayWasCalledWith(
          expectedGameId: 'fit',
          expectedUpdatedSince: null,
        );
    });
  });
}
