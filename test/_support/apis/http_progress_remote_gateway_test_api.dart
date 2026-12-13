import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/progress/http_progress_remote_gateway.dart';
import 'package:hexablock_suite/application/dtos/sync_progress_dtos.dart';
import 'package:hexablock_suite/domain/progress/progress_entry.dart';
import 'package:hexablock_suite/infrastructure/network/api_config.dart';
import 'package:hexablock_suite/infrastructure/network/http_api_client.dart';

import '../fakes/fake_http_client.dart';
import '../fakes/in_memory_token_storage.dart';

/// Testing API driving [HttpProgressRemoteGateway] with [FakeHttpClient] and [InMemoryTokenStorage].
final class HttpProgressRemoteGatewayTestApi {
  final FakeHttpClient _httpClient = FakeHttpClient();
  final InMemoryTokenStorage _tokenStorage = InMemoryTokenStorage();
  late final HttpApiClient _apiClient = HttpApiClient(
    config: ApiConfig(baseUrl: 'https://api.hexablock.test'),
    tokenStorage: _tokenStorage,
    httpClient: _httpClient,
  );
  late final HttpProgressRemoteGateway _sut = HttpProgressRemoteGateway(
    apiClient: _apiClient,
  );

  List<RemoteGameProgressDto>? _allRecords;
  RemoteGameProgressDto? _singleRecord;

  // --- GIVEN ---

  Future<HttpProgressRemoteGatewayTestApi> givenAuthenticatedBackend({
    required String token,
    required int statusCode,
    required Object payload,
  }) async {
    await _tokenStorage.writeToken(token);
    _httpClient.respondWith(statusCode: statusCode, body: jsonEncode(payload));
    return this;
  }

  // --- WHEN ---

  Future<HttpProgressRemoteGatewayTestApi> whenAllProgressIsFetched() async {
    _allRecords = await _sut.fetchAllProgress();
    return this;
  }

  Future<HttpProgressRemoteGatewayTestApi> whenGameProgressIsFetched(
    String gameId,
  ) async {
    _singleRecord = await _sut.fetchGameProgress(gameId);
    return this;
  }

  Future<HttpProgressRemoteGatewayTestApi> whenEntriesArePushed({
    required String gameId,
    required List<ProgressEntry> entries,
  }) async {
    _singleRecord = await _sut.pushEntries(gameId, entries);
    return this;
  }

  // --- THEN ---

  void thenOutboundRequestMatched({
    required String method,
    required String expectedPath,
    required String expectedBearerToken,
    Object? expectedJsonBody,
  }) {
    final request = _httpClient.lastRequest;
    expect(request.method, method);
    expect(request.uri.path, expectedPath);
    expect(request.headers['Authorization'], 'Bearer $expectedBearerToken');
    if (expectedJsonBody != null) {
      expect(jsonDecode(request.body), expectedJsonBody);
    }
  }

  void thenAllProgressRecordsDecodedTo({
    required int expectedLinesPoints,
    required int expectedFitLevelId,
    required int expectedFitStars,
    required int expectedSortLevelId,
    required int expectedSortMoves,
  }) {
    final records = _allRecords!;
    final lines = records.singleWhere((r) => r.gameId == 'lines');
    expect((lines.entries.single as ScoreEntry).points, expectedLinesPoints);

    final merge = records.singleWhere((r) => r.gameId == 'merge');
    expect(merge.entries, isEmpty);

    final fit = records.singleWhere((r) => r.gameId == 'fit');
    final rated = fit.entries.single as LevelRated;
    expect(rated.levelId.id, expectedFitLevelId);
    expect(rated.stars, expectedFitStars);

    final sort = records.singleWhere((r) => r.gameId == 'sort');
    final completed = sort.entries.single as LevelCompleted;
    expect(completed.levelId.id, expectedSortLevelId);
    expect(completed.moves, expectedSortMoves);
  }

  void thenSingleScoreRecordEquals({
    required String expectedGameId,
    required int? expectedPoints,
  }) {
    final record = _singleRecord!;
    expect(record.gameId, expectedGameId);
    if (expectedPoints == null) {
      expect(record.entries, isEmpty);
    } else {
      expect((record.entries.single as ScoreEntry).points, expectedPoints);
    }
  }

  void thenSingleMergeRecordEquals({
    required int expectedPoints,
    required int? expectedBestTile,
  }) {
    final record = _singleRecord!;
    expect(record.gameId, 'merge');
    final score = record.entries.single as ScoreEntry;
    expect(score.points, expectedPoints);
    expect(score.bestTile, expectedBestTile);
  }

  void thenSingleFitRecordEquals({
    required int expectedLevelId,
    required int expectedStars,
  }) {
    final record = _singleRecord!;
    expect(record.gameId, 'fit');
    final rated = record.entries.single as LevelRated;
    expect(rated.levelId.id, expectedLevelId);
    expect(rated.stars, expectedStars);
  }
}
