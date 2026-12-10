import '../../application/dtos/leaderboard_dtos.dart';
import '../../application/ports/i_api_client.dart';
import '../../application/ports/i_leaderboard_repository.dart';
import '../../domain/core/either.dart';
import '../../domain/game/hexa_modes.dart';
import 'leaderboard_mapper.dart';

/// 100% remote [ILeaderboardRepository] adapter backed by [IApiClient] with Bearer JWT.
final class HttpLeaderboardRepository implements ILeaderboardRepository {
  const HttpLeaderboardRepository({
    required this._apiClient,
    this._mapper = const LeaderboardMapper(),
  });

  static const String basePath = '/leaderboard';

  final IApiClient _apiClient;
  final LeaderboardMapper _mapper;

  @override
  Future<Either<LeaderboardFailure, LeaderboardPageDto>> fetchLeaderboard(
    GetLeaderboardCommand command,
  ) async {
    final gameId = LeaderboardMapper.gameIdForMode(command.mode);
    final isLevelMode =
        command.mode == HexaModes.hexaFit || command.mode == HexaModes.hexaSort;
    final queryParameters = <String, String>{
      if (isLevelMode && command.levelId != null)
        'levelId': '${command.levelId}',
      'limit': '${command.limit}',
      'offset': '${command.offset}',
    };

    try {
      final response = await _apiClient.get(
        '$basePath/$gameId',
        queryParameters: queryParameters,
        requiresAuth: true,
      );
      return Right(_mapper.fromPageJson(response.body));
    } on ApiException catch (exception) {
      return Left(_mapper.fromApiException(exception));
    } on FormatException catch (error) {
      return Left(LeaderboardFailure.unexpected(error.message));
    }
  }
}
