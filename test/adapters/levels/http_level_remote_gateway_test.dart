import 'package:flutter_test/flutter_test.dart';

import '../../_support/apis/http_level_remote_gateway_test_api.dart';
import '../../_support/mothers/level_sync_mother.dart';

void main() {
  group('HttpLevelRemoteGateway', () {
    test('should_send_public_get_levels_without_authorization_and_parse_stored_levels_when_fetching_all', () async {
      // Arrange
      final api = await HttpLevelRemoteGatewayTestApi()
          .givenStoredTokenAndPublicResponse(
            storedToken: 'unused-session-token',
            statusCode: 200,
            payload: <Map<String, Object?>>[
              LevelSyncMother.fitStoredLevelJson(
                levelId: 1,
                order: 1,
                updatedAt: LevelSyncMother.t1,
              ),
              LevelSyncMother.fitStoredLevelJson(
                levelId: 16,
                order: 16,
                updatedAt: LevelSyncMother.t2,
              ),
            ],
          );

      // Act
      await api.whenLevelsAreFetched('fit');

      // Assert
      api
        ..thenPublicGetRequestMatched(expectedPath: '/levels/fit')
        ..thenFetchedLevelsMatched(
          expectedLevelIds: <String>['1', '16'],
          expectedOrders: <int>[1, 16],
        );
    });

    test('should_attach_iso8601_utc_updated_since_query_parameter_when_incremental_sync_runs', () async {
      // Arrange
      final api = await HttpLevelRemoteGatewayTestApi()
          .givenStoredTokenAndPublicResponse(
            storedToken: 'unused-session-token',
            statusCode: 200,
            payload: <Map<String, Object?>>[
              LevelSyncMother.sortStoredLevelJson(
                levelId: 11,
                order: 11,
                updatedAt: LevelSyncMother.t3,
              ),
            ],
          );

      // Act
      await api.whenLevelsAreFetched('sort', updatedSince: LevelSyncMother.t2);

      // Assert
      api
        ..thenPublicGetRequestMatched(
          expectedPath: '/levels/sort',
          expectedQueryParameters: <String, String>{
            'updatedSince': LevelSyncMother.t2.toUtc().toIso8601String(),
          },
        )
        ..thenFetchedLevelsMatched(
          expectedLevelIds: <String>['11'],
          expectedOrders: <int>[11],
        );
    });

    test('should_send_public_get_single_level_and_parse_stored_level_dto_when_fetching_by_id', () async {
      // Arrange
      final api = await HttpLevelRemoteGatewayTestApi()
          .givenStoredTokenAndPublicResponse(
            storedToken: 'unused-session-token',
            statusCode: 200,
            payload: LevelSyncMother.fitStoredLevelJson(
              levelId: 16,
              order: 16,
              updatedAt: LevelSyncMother.t3,
            ),
          );

      // Act
      await api.whenSingleLevelIsFetched('fit', '16');

      // Assert
      api
        ..thenPublicGetRequestMatched(expectedPath: '/levels/fit/16')
        ..thenSingleLevelMatched(
          expectedGameId: 'fit',
          expectedLevelId: '16',
          expectedOrder: 16,
          expectedUpdatedAt: LevelSyncMother.t3,
        );
    });
  });
}
