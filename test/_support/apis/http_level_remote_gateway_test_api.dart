import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/levels/http_level_remote_gateway.dart';
import 'package:hexablock_suite/application/dtos/level_sync_dtos.dart';
import 'package:hexablock_suite/infrastructure/network/api_config.dart';
import 'package:hexablock_suite/infrastructure/network/http_api_client.dart';

import '../fakes/fake_http_client.dart';
import '../fakes/in_memory_token_storage.dart';

/// Testing API driving [HttpLevelRemoteGateway] with [FakeHttpClient] and [InMemoryTokenStorage].
final class HttpLevelRemoteGatewayTestApi {
  final FakeHttpClient _httpClient = FakeHttpClient();
  final InMemoryTokenStorage _tokenStorage = InMemoryTokenStorage();
  late final HttpApiClient _apiClient = HttpApiClient(
    config: ApiConfig(baseUrl: 'https://api.hexablock.test'),
    tokenStorage: _tokenStorage,
    httpClient: _httpClient,
  );
  late final HttpLevelRemoteGateway _sut = HttpLevelRemoteGateway(
    apiClient: _apiClient,
  );

  List<CachedLevelRecord>? _fetchedLevels;
  CachedLevelRecord? _fetchedSingle;

  // --- GIVEN ---

  Future<HttpLevelRemoteGatewayTestApi> givenStoredTokenAndPublicResponse({
    required String storedToken,
    required int statusCode,
    required Object payload,
  }) async {
    await _tokenStorage.writeToken(storedToken);
    _httpClient.respondWith(statusCode: statusCode, body: jsonEncode(payload));
    return this;
  }

  // --- WHEN ---

  Future<HttpLevelRemoteGatewayTestApi> whenLevelsAreFetched(
    String gameId, {
    DateTime? updatedSince,
  }) async {
    _fetchedLevels = await _sut.fetchLevels(gameId, updatedSince: updatedSince);
    return this;
  }

  Future<HttpLevelRemoteGatewayTestApi> whenSingleLevelIsFetched(
    String gameId,
    String levelId,
  ) async {
    _fetchedSingle = await _sut.fetchLevel(gameId, levelId);
    return this;
  }

  // --- THEN ---

  void thenPublicGetRequestMatched({
    required String expectedPath,
    Map<String, String>? expectedQueryParameters,
  }) {
    final request = _httpClient.lastRequest;
    expect(request.method, 'GET');
    expect(request.uri.path, expectedPath);
    expect(request.headers['Authorization'], isNull);
    if (expectedQueryParameters == null) {
      expect(request.uri.queryParameters, isEmpty);
    } else {
      expect(request.uri.queryParameters, expectedQueryParameters);
    }
  }

  void thenFetchedLevelsMatched({
    required List<String> expectedLevelIds,
    required List<int> expectedOrders,
  }) {
    expect(
      _fetchedLevels!.map((level) => level.levelId).toList(),
      expectedLevelIds,
    );
    expect(
      _fetchedLevels!.map((level) => level.order).toList(),
      expectedOrders,
    );
  }

  void thenSingleLevelMatched({
    required String expectedGameId,
    required String expectedLevelId,
    required int expectedOrder,
    required DateTime expectedUpdatedAt,
  }) {
    final record = _fetchedSingle!;
    expect(record.gameId, expectedGameId);
    expect(record.levelId, expectedLevelId);
    expect(record.order, expectedOrder);
    expect(record.updatedAt, expectedUpdatedAt);
  }
}
