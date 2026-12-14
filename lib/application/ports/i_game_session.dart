import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../dtos/snapshot_dtos.dart';

/// The game in progress, seen through DTOs only.
abstract interface class IGameSession {
  Either<GameError, MoveResultDto> apply(Object details);

  Either<GameError, GameSnapshotDto> undo();

  Either<GameError, GameSnapshotDto> redo();

  /// Stores the progress of a run still in progress, if its variant keeps
  /// progress before the game ends.
  Future<void> saveProgressSoFar();
}

/// Holds the single game in progress.
abstract interface class IActiveGameSession {
  IGameSession? getActive();

  void replace(IGameSession session);
}
