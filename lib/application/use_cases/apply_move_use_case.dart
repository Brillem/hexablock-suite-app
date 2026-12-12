import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../dtos/command_dtos.dart';
import '../dtos/snapshot_dtos.dart';
import '../ports/i_command_handler.dart';
import '../ports/i_game_session.dart';
import '../ports/i_mappers.dart';

/// Applies one typed action to the session that supplied the handler.
final class ApplyMoveUseCase<TDetails, TMove>
    implements
        ICommandHandler<
          ApplyMoveCommand<TDetails>,
          Either<GameError, MoveResultDto>
        > {
  ApplyMoveUseCase(this._activeSession, this._session, this._mapper);

  final IActiveGameSession _activeSession;
  final IGameSession<TMove>? _session;
  final IMoveMapper<TDetails, TMove> _mapper;

  @override
  Future<Either<GameError, MoveResultDto>> execute(
    ApplyMoveCommand<TDetails> command,
  ) async {
    final session = _session;
    if (session == null || !_activeSession.isActive(session.id)) {
      return const Left(GameError('No game in progress'));
    }
    return _mapper.toMove(command.details).flatMap(session.apply);
  }
}
