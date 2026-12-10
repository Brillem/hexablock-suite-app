import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/leaderboard/http_leaderboard_repository.dart';
import 'package:hexablock_suite/application/dtos/leaderboard_dtos.dart';
import 'package:hexablock_suite/domain/core/either.dart';
import 'package:hexablock_suite/infrastructure/network/api_config.dart';
import 'package:hexablock_suite/infrastructure/network/http_api_client.dart';

import '../fakes/fake_http_client.dart';
import '../fakes/in_memory_token_storage.dart';

/// Testing API driving [HttpLeaderboardRepository] with [FakeHttpClient] and [InMemoryTokenStorage].
final class HttpLeaderboardRepositoryTestApi {
  final FakeHttpClient _httpClient = FakeHttpClient();
  final InMemoryTokenStorage _tokenStorage = InMemoryTokenStorage();
  late final HttpApiClient _apiClient = HttpApiClient(
    config: ApiConfig(baseUrl: 'https://api.hexablock.test'),
    tokenStorage: _tokenStorage,
    httpClient: _httpClient,
  );
  late final HttpLeaderboardRepository _sut = HttpLeaderboardRepository(
    apiClient: _apiClient,
  );

  Either<LeaderboardFailure, LeaderboardPageDto>? _result;

  // --- GIVEN ---

  Future<HttpLeaderboardRepositoryTestApi> givenAuthenticatedBackendJson({
    required String token,
    required int statusCode,
    required Object payload,
  }) async {
    await _tokenStorage.writeToken(token);
    _httpClient.respondWith(statusCode: statusCode, body: jsonEncode(payload));
    return this;
  }

  Future<HttpLeaderboardRepositoryTestApi> givenAuthenticatedBackendRawError({
    required String token,
    required int statusCode,
    required String rawJson,
  }) async {
    await _tokenStorage.writeToken(token);
    _httpClient.respondWith(statusCode: statusCode, body: rawJson);
    return this;
  }

  Future<HttpLeaderboardRepositoryTestApi> givenNetworkIsUnreachable(
    String token,
  ) async {
    await _tokenStorage.writeToken(token);
    _httpClient.failWith(const SocketException('Connection refused'));
    return this;
  }

  // --- WHEN ---

  Future<HttpLeaderboardRepositoryTestApi> whenLeaderboardIsFetched(
    GetLeaderboardCommand command,
  ) async {
    _result = await _sut.fetchLeaderboard(command);
    return this;
  }

  // --- THEN ---

  void thenOutboundGetMatched({
    required String expectedPath,
    required String expectedBearerToken,
    required Map<String, String> expectedQueryParameters,
  }) {
    final request = _httpClient.lastRequest;
    expect(request.method, 'GET');
    expect(request.uri.path, expectedPath);
    expect(request.headers['Authorization'], 'Bearer $expectedBearerToken');
    expect(request.uri.queryParameters, expectedQueryParameters);
  }

  void thenFirstItemMatched({
    required int expectedRank,
    required String expectedUsername,
    int? expectedBestScore,
    int? expectedStars,
    int? expectedBestMoves,
  }) {
    final page = _result!.fold(
      (failure) => fail('Expected leaderboard page, got $failure'),
      (page) => page,
    );
    final first = page.items.first;
    expect(first.rank, expectedRank);
    expect(first.username, expectedUsername);
    expect(first.bestScore, expectedBestScore);
    expect(first.stars, expectedStars);
    expect(first.bestMoves, expectedBestMoves);
  }

  void thenFailedWithCode(LeaderboardFailureCode expectedCode) {
    final failure = _result!.fold(
      (failure) => failure,
      (page) => fail('Expected failure $expectedCode, got $page'),
    );
    expect(failure.code, expectedCode);
  }
}
