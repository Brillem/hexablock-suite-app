import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../dtos/command_dtos.dart';
import '../dtos/snapshot_dtos.dart';
import '../ports/i_command_handler.dart';
import '../ports/i_game_session.dart';

/// Applies one move to the game in progress.
final class ApplyMoveUseCase
    implements
        ICommandHandler<
          ApplyMoveCommand<Object>,
          Either<GameError, GameSnapshotDto>
        > {
  ApplyMoveUseCase(this._activeSession);

  final IActiveGameSession _activeSession;

  @override
  Future<Either<GameError, GameSnapshotDto>> execute(
    ApplyMoveCommand<Object> command,
  ) async {
    final session = _activeSession.getActive();
    if (session == null) return const Left(GameError('No game in progress'));
    return session.apply(command.details);
  }
}
