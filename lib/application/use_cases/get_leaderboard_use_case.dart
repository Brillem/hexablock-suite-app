import '../../domain/core/either.dart';
import '../../domain/game/hexa_modes.dart';
import '../dtos/leaderboard_dtos.dart';
import '../ports/i_command_handler.dart';
import '../ports/i_leaderboard_repository.dart';

/// Validates query preconditions and fetches one page of the global leaderboard.
final class GetLeaderboardUseCase
    implements
        ICommandHandler<
          GetLeaderboardCommand,
          Either<LeaderboardFailure, LeaderboardPageDto>
        > {
  const GetLeaderboardUseCase(this._repository);

  final ILeaderboardRepository _repository;

  @override
  Future<Either<LeaderboardFailure, LeaderboardPageDto>> execute(
    GetLeaderboardCommand command,
  ) async {
    if (command.limit < GetLeaderboardCommand.minLimit ||
        command.limit > GetLeaderboardCommand.maxLimit) {
      return Left(
        LeaderboardFailure.validationError(
          'Limit must be between ${GetLeaderboardCommand.minLimit} '
          'and ${GetLeaderboardCommand.maxLimit}.',
        ),
      );
    }

    if (command.offset < 0) {
      return Left(
        LeaderboardFailure.validationError('Offset must be zero or positive.'),
      );
    }

    final requiresLevel =
        command.mode == HexaModes.hexaFit || command.mode == HexaModes.hexaSort;
    if (requiresLevel) {
      final levelId = command.levelId;
      if (levelId == null || levelId < 1) {
        return Left(
          LeaderboardFailure.validationError(
            'A valid levelId (>= 1) is required for Fit and Sort leaderboards.',
          ),
        );
      }
    } else if (command.levelId != null) {
      return Left(
        LeaderboardFailure.validationError(
          'levelId must not be provided for Lines and Merge leaderboards.',
        ),
      );
    }

    return _repository.fetchLeaderboard(command);
  }
}
