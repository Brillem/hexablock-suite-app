import '../../application/dtos/leaderboard_dtos.dart';
import '../../application/ports/i_api_client.dart';
import '../../domain/game/hexa_modes.dart';

/// Maps `GET /leaderboard/{gameId}` JSON payloads and [ApiException]s between
/// the backend OpenAPI contract and application leaderboard DTOs.
final class LeaderboardMapper {
  const LeaderboardMapper();

  static String gameIdForMode(HexaModes mode) => switch (mode) {
    HexaModes.hexaLine => 'lines',
    HexaModes.hexaFit => 'fit',
    HexaModes.hexaSort => 'sort',
    HexaModes.hexaMerge => 'merge',
  };

  static HexaModes? modeForGameId(String gameId) => switch (gameId) {
    'lines' => HexaModes.hexaLine,
    'fit' => HexaModes.hexaFit,
    'sort' => HexaModes.hexaSort,
    'merge' => HexaModes.hexaMerge,
    _ => null,
  };

  /// Decodes `LeaderboardPageDto` matching `openapi.yaml`.
  LeaderboardPageDto fromPageJson(Object? body) {
    if (body is! Map<String, Object?>) {
      throw const FormatException('Leaderboard page must be a JSON object.');
    }

    final gameId = body['gameId'];
    if (gameId is! String || gameId.trim().isEmpty) {
      throw const FormatException('Leaderboard page is missing gameId.');
    }

    final total = body['total'];
    if (total is! num) {
      throw const FormatException('Leaderboard page is missing numeric total.');
    }

    final rawLevelId = body['levelId'];
    final levelId = rawLevelId is num ? rawLevelId.toInt() : null;

    final rawItems = body['items'];
    if (rawItems is! List<Object?>) {
      throw const FormatException('Leaderboard page is missing items array.');
    }

    return LeaderboardPageDto(
      gameId: gameId,
      levelId: levelId,
      total: total.toInt(),
      items: rawItems.map(fromItemJson).toList(growable: false),
    );
  }

  /// Decodes a single `LeaderboardItemDto` preserving only its present metric.
  LeaderboardItemDto fromItemJson(Object? raw) {
    if (raw is! Map<String, Object?>) {
      throw const FormatException('Leaderboard item must be a JSON object.');
    }

    final rank = raw['rank'];
    if (rank is! num) {
      throw const FormatException('Leaderboard item is missing numeric rank.');
    }

    final username = raw['username'];
    if (username is! String || username.trim().isEmpty) {
      throw const FormatException('Leaderboard item is missing username.');
    }

    final rawAchievedAt = raw['achievedAt'];
    if (rawAchievedAt is! String || rawAchievedAt.trim().isEmpty) {
      throw const FormatException('Leaderboard item is missing achievedAt.');
    }
    final achievedAt = DateTime.parse(rawAchievedAt).toUtc();

    final bestScore = raw['bestScore'] is num
        ? (raw['bestScore']! as num).toInt()
        : null;
    final stars = raw['stars'] is num ? (raw['stars']! as num).toInt() : null;
    final bestMoves = raw['bestMoves'] is num
        ? (raw['bestMoves']! as num).toInt()
        : null;

    return LeaderboardItemDto(
      rank: rank.toInt(),
      username: username,
      achievedAt: achievedAt,
      bestScore: bestScore,
      stars: stars,
      bestMoves: bestMoves,
    );
  }

  /// Translates [ApiException] into a typed [LeaderboardFailure].
  LeaderboardFailure fromApiException(ApiException exception) {
    if (exception.isConnectivityError) {
      return LeaderboardFailure.networkError(exception.message);
    }
    if (exception.isUnauthorized || exception.statusCode == 401) {
      return LeaderboardFailure.unauthorized(exception.message);
    }
    if (exception.statusCode == 404) {
      return LeaderboardFailure.levelNotFound(exception.message);
    }
    if (exception.statusCode == 400 || exception.statusCode == 422) {
      return LeaderboardFailure.validationError(exception.message);
    }
    return LeaderboardFailure.unexpected(exception.message);
  }
}
