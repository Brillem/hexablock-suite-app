import '../../domain/game/hexa_modes.dart';

/// Query command requesting one page of the global leaderboard.
final class GetLeaderboardCommand {
  const GetLeaderboardCommand({
    required this.mode,
    this.levelId,
    this.limit = defaultLimit,
    this.offset = defaultOffset,
  });

  static const int defaultLimit = 20;
  static const int defaultOffset = 0;
  static const int minLimit = 1;
  static const int maxLimit = 100;

  final HexaModes mode;
  final int? levelId;
  final int limit;
  final int offset;

  @override
  bool operator ==(Object other) =>
      other is GetLeaderboardCommand &&
      other.mode == mode &&
      other.levelId == levelId &&
      other.limit == limit &&
      other.offset == offset;

  @override
  int get hashCode => Object.hash(mode, levelId, limit, offset);
}

/// One ranked player entry returned by `GET /leaderboard/{gameId}`.
final class LeaderboardItemDto {
  const LeaderboardItemDto({
    required this.rank,
    required this.username,
    required this.achievedAt,
    this.bestScore,
    this.stars,
    this.bestMoves,
  });

  final int rank;
  final String username;
  final DateTime achievedAt;
  final int? bestScore;
  final int? stars;
  final int? bestMoves;

  @override
  bool operator ==(Object other) =>
      other is LeaderboardItemDto &&
      other.rank == rank &&
      other.username == username &&
      other.achievedAt == achievedAt &&
      other.bestScore == bestScore &&
      other.stars == stars &&
      other.bestMoves == bestMoves;

  @override
  int get hashCode =>
      Object.hash(rank, username, achievedAt, bestScore, stars, bestMoves);
}

/// One paginated response returned by `GET /leaderboard/{gameId}`.
final class LeaderboardPageDto {
  LeaderboardPageDto({
    required this.gameId,
    this.levelId,
    required this.total,
    required Iterable<LeaderboardItemDto> items,
  }) : items = List<LeaderboardItemDto>.unmodifiable(items);

  final String gameId;
  final int? levelId;
  final int total;
  final List<LeaderboardItemDto> items;
}

/// Typed classification for leaderboard query failures.
enum LeaderboardFailureCode {
  unauthorized,
  levelNotFound,
  validationError,
  networkError,
  unexpected,
}

/// Value object describing why fetching the global leaderboard failed.
final class LeaderboardFailure {
  const LeaderboardFailure({required this.code, required this.message});

  factory LeaderboardFailure.unauthorized([
    String message = 'Sign in to view the global leaderboard.',
  ]) => LeaderboardFailure(
    code: LeaderboardFailureCode.unauthorized,
    message: message,
  );

  factory LeaderboardFailure.levelNotFound([
    String message = 'Requested level was not found.',
  ]) => LeaderboardFailure(
    code: LeaderboardFailureCode.levelNotFound,
    message: message,
  );

  factory LeaderboardFailure.validationError([
    String message = 'Invalid leaderboard query parameters.',
  ]) => LeaderboardFailure(
    code: LeaderboardFailureCode.validationError,
    message: message,
  );

  factory LeaderboardFailure.networkError([
    String message = 'Could not reach the server. Check your connection.',
  ]) => LeaderboardFailure(
    code: LeaderboardFailureCode.networkError,
    message: message,
  );

  factory LeaderboardFailure.unexpected([
    String message =
        'An unexpected error occurred while loading the leaderboard.',
  ]) => LeaderboardFailure(
    code: LeaderboardFailureCode.unexpected,
    message: message,
  );

  final LeaderboardFailureCode code;
  final String message;

  @override
  bool operator ==(Object other) =>
      other is LeaderboardFailure &&
      other.code == code &&
      other.message == message;

  @override
  int get hashCode => Object.hash(code, message);

  @override
  String toString() => 'LeaderboardFailure(code: $code, message: $message)';
}
