import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../dtos/snapshot_dtos.dart';

/// Identifies one live game in this application instance.
final class GameSessionId {}

abstract interface class IGameSession<TMove> {
  GameSessionId get id;

  Either<GameError, MoveResultDto> apply(TMove move);

  Either<GameError, GameSnapshotDto> undo();

  Either<GameError, GameSnapshotDto> redo();
}

abstract interface class IActiveGameSession {
  bool isActive(GameSessionId id);

  void replace(GameSessionId id);
}

/// Receives a new session and its initial view after a successful start.
abstract interface class IGameSessionBinder<TMove> {
  void bind(IGameSession<TMove> session, GameSnapshotDto initialSnapshot);
}
