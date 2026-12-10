import '../../domain/core/either.dart';
import '../dtos/leaderboard_dtos.dart';

/// Port abstracting remote global leaderboard queries.
abstract interface class ILeaderboardRepository {
  /// Fetches one page of global rankings matching [command].
  Future<Either<LeaderboardFailure, LeaderboardPageDto>> fetchLeaderboard(
    GetLeaderboardCommand command,
  );
}
