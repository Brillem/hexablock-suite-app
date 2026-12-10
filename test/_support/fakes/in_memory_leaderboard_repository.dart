import 'package:hexablock_suite/application/dtos/leaderboard_dtos.dart';
import 'package:hexablock_suite/application/ports/i_leaderboard_repository.dart';
import 'package:hexablock_suite/domain/core/either.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

/// Deterministic in-memory [ILeaderboardRepository] fake for use-case and widget tests.
final class InMemoryLeaderboardRepository implements ILeaderboardRepository {
  final Map<HexaModes, LeaderboardPageDto> _pagesByMode =
      <HexaModes, LeaderboardPageDto>{};
  LeaderboardFailure? _nextFailure;
  final List<GetLeaderboardCommand> recordedCommands =
      <GetLeaderboardCommand>[];

  void stubPage(HexaModes mode, LeaderboardPageDto page) {
    _pagesByMode[mode] = page;
    _nextFailure = null;
  }

  void stubFailure(LeaderboardFailure failure) {
    _nextFailure = failure;
  }

  void clearFailure() {
    _nextFailure = null;
  }

  @override
  Future<Either<LeaderboardFailure, LeaderboardPageDto>> fetchLeaderboard(
    GetLeaderboardCommand command,
  ) async {
    recordedCommands.add(command);
    if (_nextFailure != null) {
      return Left(_nextFailure!);
    }
    final page = _pagesByMode[command.mode];
    if (page == null) {
      return Right(
        LeaderboardPageDto(
          gameId: command.mode.name,
          levelId: command.levelId,
          total: 0,
          items: const <LeaderboardItemDto>[],
        ),
      );
    }
    return Right(page);
  }
}
