import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../dtos/command_dtos.dart';
import '../dtos/snapshot_dtos.dart';
import 'i_command_handler.dart';

typedef MoveHandler<TDetails> =
    ICommandHandler<
      ApplyMoveCommand<TDetails>,
      Either<GameError, MoveResultDto>
    >;

final class BoundGameActions<TActions> {
  const BoundGameActions({
    required this.initialSnapshot,
    required this.moves,
    required this.undo,
    required this.redo,
  });

  final GameSnapshotDto initialSnapshot;
  final TActions moves;
  final ICommandHandler<UndoMoveCommand, Either<GameError, GameSnapshotDto>>
  undo;
  final ICommandHandler<RedoMoveCommand, Either<GameError, GameSnapshotDto>>
  redo;
}

/// Starts a game and returns the controls bound to that game.
abstract interface class IGameLauncher<TActions> {
  Future<BoundGameActions<TActions>> start();
}
