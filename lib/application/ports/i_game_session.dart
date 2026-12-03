import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../dtos/snapshot_dtos.dart';

/// The game in progress, seen through DTOs only.
abstract interface class IGameSession {
  Either<GameError, GameSnapshotDto> apply(Object details);

  Either<GameError, GameSnapshotDto> undo();

  Either<GameError, GameSnapshotDto> redo();
}

/// Holds the single game in progress.
abstract interface class IActiveGameSession {
  IGameSession? getActive();

  void replace(IGameSession session);
}
