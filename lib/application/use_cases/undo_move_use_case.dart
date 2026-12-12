import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../dtos/command_dtos.dart';
import '../dtos/snapshot_dtos.dart';
import '../ports/i_command_handler.dart';
import '../ports/i_game_session.dart';

final class UndoMoveUseCase<TMove>
    implements
        ICommandHandler<UndoMoveCommand, Either<GameError, GameSnapshotDto>> {
  UndoMoveUseCase(this._activeSession, this._session);

  final IActiveGameSession _activeSession;
  final IGameSession<TMove> _session;

  @override
  Future<Either<GameError, GameSnapshotDto>> execute(
    UndoMoveCommand command,
  ) async {
    if (!_activeSession.isActive(_session.id)) {
      return const Left(GameError('No game in progress'));
    }
    return _session.undo();
  }
}
