import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/progress/progress_entry.dart';

import '../../_support/apis/http_progress_remote_gateway_test_api.dart';
import '../../_support/mothers/progress_sync_mother.dart';

void main() {
  group('HttpProgressRemoteGateway and ProgressApiMapper', () {
    test('should_send_bearer_get_progress_and_decode_all_record_types_when_fetching_all', () async {
      // Arrange
      final api = await HttpProgressRemoteGatewayTestApi()
          .givenAuthenticatedBackend(
            token: ProgressSyncMother.sampleToken,
            statusCode: 200,
            payload: ProgressSyncMother.backendAllProgressJson(
              linesBestScore: 2400,
              mergeBestScore: null,
            ),
          );

      // Act
      await api.whenAllProgressIsFetched();

      // Assert
      api
        ..thenOutboundRequestMatched(
          method: 'GET',
          expectedPath: '/progress',
          expectedBearerToken: ProgressSyncMother.sampleToken,
        )
        ..thenAllProgressRecordsDecodedTo(
          expectedLinesPoints: 2400,
          expectedFitLevelId: 1,
          expectedFitStars: 3,
          expectedSortLevelId: 2,
          expectedSortMoves: 9,
        );
    });

    test('should_send_bearer_get_progress_by_game_id_and_handle_null_best_score_when_empty', () async {
      // Arrange
      final api = await HttpProgressRemoteGatewayTestApi()
          .givenAuthenticatedBackend(
            token: ProgressSyncMother.sampleToken,
            statusCode: 200,
            payload: ProgressSyncMother.backendScoreRecordJson(
              gameId: 'merge',
              bestScore: null,
            ),
          );

      // Act
      await api.whenGameProgressIsFetched('merge');

      // Assert
      api
        ..thenOutboundRequestMatched(
          method: 'GET',
          expectedPath: '/progress/merge',
          expectedBearerToken: ProgressSyncMother.sampleToken,
        )
        ..thenSingleScoreRecordEquals(
          expectedGameId: 'merge',
          expectedPoints: null,
        );
    });

    test(
      'should_post_entries_matching_openapi_schema_when_pushing_score_entries',
      () async {
        // Arrange
        final api = await HttpProgressRemoteGatewayTestApi()
            .givenAuthenticatedBackend(
              token: ProgressSyncMother.sampleToken,
              statusCode: 200,
              payload: ProgressSyncMother.backendScoreRecordJson(
                gameId: 'lines',
                bestScore: 1840,
              ),
            );

        // Act
        await api.whenEntriesArePushed(
          gameId: 'lines',
          entries: <ProgressEntry>[ProgressSyncMother.linesScore(1840)],
        );

        // Assert
        api
          ..thenOutboundRequestMatched(
            method: 'POST',
            expectedPath: '/progress/lines/entries',
            expectedBearerToken: ProgressSyncMother.sampleToken,
            expectedJsonBody: <String, Object?>{
              'entries': <Map<String, Object?>>[
                <String, Object?>{'type': 'score', 'points': 1840},
              ],
            },
          )
          ..thenSingleScoreRecordEquals(
            expectedGameId: 'lines',
            expectedPoints: 1840,
          );
      },
    );

    test('should_post_level_rated_and_level_completed_payloads_matching_openapi_schema_when_pushing', () async {
      // Arrange
      final fitApi = await HttpProgressRemoteGatewayTestApi()
          .givenAuthenticatedBackend(
            token: ProgressSyncMother.sampleToken,
            statusCode: 200,
            payload: ProgressSyncMother.backendFitRecordJson(
              levelId: 4,
              stars: 3,
            ),
          );
      final sortApi = await HttpProgressRemoteGatewayTestApi()
          .givenAuthenticatedBackend(
            token: ProgressSyncMother.sampleToken,
            statusCode: 200,
            payload: ProgressSyncMother.backendSortRecordJson(
              levelId: 2,
              bestMoves: 11,
            ),
          );

      // Act
      await fitApi.whenEntriesArePushed(
        gameId: 'fit',
        entries: <ProgressEntry>[
          ProgressSyncMother.fitLevelStars(levelId: 4, stars: 3),
        ],
      );
      await sortApi.whenEntriesArePushed(
        gameId: 'sort',
        entries: <ProgressEntry>[
          ProgressSyncMother.sortLevelMoves(levelId: 2, moves: 11),
        ],
      );

      // Assert
      fitApi
        ..thenOutboundRequestMatched(
          method: 'POST',
          expectedPath: '/progress/fit/entries',
          expectedBearerToken: ProgressSyncMother.sampleToken,
          expectedJsonBody: <String, Object?>{
            'entries': <Map<String, Object?>>[
              <String, Object?>{'type': 'levelRated', 'levelId': 4, 'stars': 3},
            ],
          },
        )
        ..thenSingleFitRecordEquals(expectedLevelId: 4, expectedStars: 3);

      sortApi.thenOutboundRequestMatched(
        method: 'POST',
        expectedPath: '/progress/sort/entries',
        expectedBearerToken: ProgressSyncMother.sampleToken,
        expectedJsonBody: <String, Object?>{
          'entries': <Map<String, Object?>>[
            <String, Object?>{
              'type': 'levelCompleted',
              'levelId': 2,
              'moves': 11,
            },
          ],
        },
      );
    });

    test(
      'should_send_and_decode_the_best_tile_when_pushing_a_merge_score',
      () async {
        // Arrange
        final api = await HttpProgressRemoteGatewayTestApi()
            .givenAuthenticatedBackend(
              token: ProgressSyncMother.sampleToken,
              statusCode: 200,
              payload: ProgressSyncMother.backendMergeRecordJson(
                bestScore: 1840,
                bestTile: 256,
              ),
            );

        // Act
        await api.whenEntriesArePushed(
          gameId: 'merge',
          entries: <ProgressEntry>[
            ProgressSyncMother.mergeScore(1840, bestTile: 256),
          ],
        );

        // Assert
        api
          ..thenOutboundRequestMatched(
            method: 'POST',
            expectedPath: '/progress/merge/entries',
            expectedBearerToken: ProgressSyncMother.sampleToken,
            expectedJsonBody: <String, Object?>{
              'entries': <Object?>[
                <String, Object?>{
                  'type': 'score',
                  'points': 1840,
                  'bestTile': 256,
                },
              ],
            },
          )
          ..thenSingleMergeRecordEquals(
            expectedPoints: 1840,
            expectedBestTile: 256,
          );
      },
    );

    test('should_omit_the_best_tile_when_pushing_a_lines_score', () async {
      // Arrange
      final api = await HttpProgressRemoteGatewayTestApi()
          .givenAuthenticatedBackend(
            token: ProgressSyncMother.sampleToken,
            statusCode: 200,
            payload: ProgressSyncMother.backendScoreRecordJson(bestScore: 90),
          );

      // Act
      await api.whenEntriesArePushed(
        gameId: 'lines',
        entries: <ProgressEntry>[ProgressSyncMother.linesScore(90)],
      );

      // Assert
      api.thenOutboundRequestMatched(
        method: 'POST',
        expectedPath: '/progress/lines/entries',
        expectedBearerToken: ProgressSyncMother.sampleToken,
        expectedJsonBody: <String, Object?>{
          'entries': <Object?>[
            <String, Object?>{'type': 'score', 'points': 90},
          ],
        },
      );
    });

    test('should_decode_no_best_tile_when_an_older_backend_omits_it', () async {
      // Arrange
      final api = await HttpProgressRemoteGatewayTestApi()
          .givenAuthenticatedBackend(
            token: ProgressSyncMother.sampleToken,
            statusCode: 200,
            payload: ProgressSyncMother.backendScoreRecordJson(
              gameId: 'merge',
              bestScore: 500,
            ),
          );

      // Act
      await api.whenGameProgressIsFetched('merge');

      // Assert
      api.thenSingleMergeRecordEquals(
        expectedPoints: 500,
        expectedBestTile: null,
      );
    });
  });
}
