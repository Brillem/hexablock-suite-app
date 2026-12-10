import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/dtos/leaderboard_dtos.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../../_support/apis/http_leaderboard_repository_test_api.dart';
import '../../_support/mothers/leaderboard_mother.dart';

void main() {
  group('HttpLeaderboardRepository and LeaderboardMapper', () {
    test('should_send_bearer_get_without_level_id_and_parse_best_score_when_fetching_lines', () async {
      // Arrange
      final api = await HttpLeaderboardRepositoryTestApi()
          .givenAuthenticatedBackendJson(
            token: LeaderboardMother.sampleToken,
            statusCode: 200,
            payload: LeaderboardMother.backendLinesPageJson(),
          );

      // Act
      await api.whenLeaderboardIsFetched(
        const GetLeaderboardCommand(
          mode: HexaModes.hexaLine,
          limit: 10,
          offset: 20,
        ),
      );

      // Assert
      api
        ..thenOutboundGetMatched(
          expectedPath: '/leaderboard/lines',
          expectedBearerToken: LeaderboardMother.sampleToken,
          expectedQueryParameters: <String, String>{
            'limit': '10',
            'offset': '20',
          },
        )
        ..thenFirstItemMatched(
          expectedRank: 1,
          expectedUsername: 'arcade_ace',
          expectedBestScore: 5400,
        );
    });

    test('should_include_level_id_and_parse_stars_and_best_moves_when_fetching_fit_and_sort', () async {
      // Arrange
      final fitApi = await HttpLeaderboardRepositoryTestApi()
          .givenAuthenticatedBackendJson(
            token: LeaderboardMother.sampleToken,
            statusCode: 200,
            payload: LeaderboardMother.backendFitPageJson(levelId: 3),
          );
      final sortApi = await HttpLeaderboardRepositoryTestApi()
          .givenAuthenticatedBackendJson(
            token: LeaderboardMother.sampleToken,
            statusCode: 200,
            payload: LeaderboardMother.backendSortPageJson(levelId: 2),
          );

      // Act
      await fitApi.whenLeaderboardIsFetched(
        const GetLeaderboardCommand(mode: HexaModes.hexaFit, levelId: 3),
      );
      await sortApi.whenLeaderboardIsFetched(
        const GetLeaderboardCommand(mode: HexaModes.hexaSort, levelId: 2),
      );

      // Assert
      fitApi
        ..thenOutboundGetMatched(
          expectedPath: '/leaderboard/fit',
          expectedBearerToken: LeaderboardMother.sampleToken,
          expectedQueryParameters: <String, String>{
            'levelId': '3',
            'limit': '20',
            'offset': '0',
          },
        )
        ..thenFirstItemMatched(
          expectedRank: 1,
          expectedUsername: 'fit_master',
          expectedStars: 3,
        );

      sortApi
        ..thenOutboundGetMatched(
          expectedPath: '/leaderboard/sort',
          expectedBearerToken: LeaderboardMother.sampleToken,
          expectedQueryParameters: <String, String>{
            'levelId': '2',
            'limit': '20',
            'offset': '0',
          },
        )
        ..thenFirstItemMatched(
          expectedRank: 1,
          expectedUsername: 'sort_pro',
          expectedBestMoves: 8,
        );
    });

    test('should_map_401_404_400_and_socket_errors_to_typed_leaderboard_failures_when_requests_fail', () async {
      // Arrange
      final api401 = await HttpLeaderboardRepositoryTestApi()
          .givenAuthenticatedBackendRawError(
            token: LeaderboardMother.sampleToken,
            statusCode: 401,
            rawJson: LeaderboardMother.unauthorizedErrorJson(),
          );
      final api404 = await HttpLeaderboardRepositoryTestApi()
          .givenAuthenticatedBackendRawError(
            token: LeaderboardMother.sampleToken,
            statusCode: 404,
            rawJson: LeaderboardMother.levelNotFoundErrorJson(),
          );
      final api400 = await HttpLeaderboardRepositoryTestApi()
          .givenAuthenticatedBackendRawError(
            token: LeaderboardMother.sampleToken,
            statusCode: 400,
            rawJson: LeaderboardMother.validationErrorJson(),
          );
      final apiNetwork = await HttpLeaderboardRepositoryTestApi()
          .givenNetworkIsUnreachable(LeaderboardMother.sampleToken);

      // Act
      await api401.whenLeaderboardIsFetched(
        const GetLeaderboardCommand(mode: HexaModes.hexaLine),
      );
      await api404.whenLeaderboardIsFetched(
        const GetLeaderboardCommand(mode: HexaModes.hexaFit, levelId: 99),
      );
      await api400.whenLeaderboardIsFetched(
        const GetLeaderboardCommand(mode: HexaModes.hexaLine),
      );
      await apiNetwork.whenLeaderboardIsFetched(
        const GetLeaderboardCommand(mode: HexaModes.hexaMerge),
      );

      // Assert
      api401.thenFailedWithCode(LeaderboardFailureCode.unauthorized);
      api404.thenFailedWithCode(LeaderboardFailureCode.levelNotFound);
      api400.thenFailedWithCode(LeaderboardFailureCode.validationError);
      apiNetwork.thenFailedWithCode(LeaderboardFailureCode.networkError);
    });
  });
}
