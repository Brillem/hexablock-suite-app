import 'dart:convert';

import '../../application/dtos/level_sync_dtos.dart';
import '../../application/ports/i_api_client.dart';
import '../../application/ports/i_level_remote_gateway.dart';

/// [ILevelRemoteGateway] adapter backed by [IApiClient] for public `/levels` endpoints.
///
/// Aligns 1:1 with `StoredLevelResponseDto` in `openapi.yaml`.
final class HttpLevelRemoteGateway implements ILevelRemoteGateway {
  const HttpLevelRemoteGateway({required this._apiClient});

  static const String basePath = '/levels';

  final IApiClient _apiClient;

  @override
  Future<List<CachedLevelRecord>> fetchLevels(
    String gameId, {
    DateTime? updatedSince,
  }) async {
    final queryParameters = updatedSince == null
        ? null
        : <String, String>{
            'updatedSince': updatedSince.toUtc().toIso8601String(),
          };
    final response = await _apiClient.get(
      '$basePath/$gameId',
      queryParameters: queryParameters,
      requiresAuth: false,
    );

    final body = response.body;
    if (body is! List<Object?>) {
      throw const FormatException('Expected a JSON array of stored levels.');
    }
    return body
        .map((item) => _parseStoredLevel(item, fallbackGameId: gameId))
        .toList(growable: false);
  }

  @override
  Future<CachedLevelRecord> fetchLevel(String gameId, String levelId) async {
    final response = await _apiClient.get(
      '$basePath/$gameId/$levelId',
      requiresAuth: false,
    );
    return _parseStoredLevel(response.body, fallbackGameId: gameId);
  }

  static CachedLevelRecord _parseStoredLevel(
    Object? raw, {
    required String fallbackGameId,
  }) {
    if (raw is! Map<String, Object?>) {
      throw const FormatException('Stored level item must be a JSON object.');
    }

    final rawGameId = raw['gameId'];
    final gameId = rawGameId is String && rawGameId.trim().isNotEmpty
        ? rawGameId
        : fallbackGameId;

    final rawLevelId = raw['levelId'];
    final String levelId;
    if (rawLevelId is num) {
      levelId = '${rawLevelId.toInt()}';
    } else if (rawLevelId is String && rawLevelId.trim().isNotEmpty) {
      levelId = rawLevelId.trim();
    } else {
      throw const FormatException('Stored level is missing a valid levelId.');
    }

    final rawOrder = raw['order'];
    if (rawOrder is! num) {
      throw const FormatException('Stored level is missing a numeric order.');
    }

    final rawUpdatedAt = raw['updatedAt'];
    if (rawUpdatedAt is! String || rawUpdatedAt.trim().isEmpty) {
      throw const FormatException('Stored level is missing updatedAt.');
    }
    final updatedAt = DateTime.parse(rawUpdatedAt).toUtc();

    return CachedLevelRecord(
      gameId: gameId,
      levelId: levelId,
      order: rawOrder.toInt(),
      payloadJson: jsonEncode(raw),
      updatedAt: updatedAt,
    );
  }
}
