import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../dtos/command_dtos.dart';
import '../dtos/saved_game_dtos.dart';
import '../dtos/snapshot_dtos.dart';
import '../session/game_journal.dart';
import 'authorized_command_handler.dart';

/// Starts recording a free play game once it has started.
final class JournaledStartRun
    extends AspectDecorator<StartRunCommand<Object>, StartGameDto> {
  JournaledStartRun(super.next, this._journal);

  final GameJournal _journal;

  @override
  Future<StartGameDto> execute(StartRunCommand<Object> command) async {
    final started = await next.execute(command);
    await _journal.begin(command.mode, SavedRunStart(options: command.options));
    return started;
  }
}

/// Starts recording a level once it has started.
final class JournaledStartLevel
    extends AspectDecorator<StartLevelCommand, StartGameDto> {
  JournaledStartLevel(super.next, this._journal);

  final GameJournal _journal;

  @override
  Future<StartGameDto> execute(StartLevelCommand command) async {
    final started = await next.execute(command);
    await _journal.begin(
      command.levelId.getMode(),
      SavedLevelStart(levelId: command.levelId),
    );
    return started;
  }
}

/// Records each accepted move.
final class JournaledApplyMove
    extends
        AspectDecorator<
          ApplyMoveCommand<Object>,
          Either<GameError, MoveResultDto>
        > {
  JournaledApplyMove(super.next, this._journal);

  final GameJournal _journal;

  @override
  Future<Either<GameError, MoveResultDto>> execute(
    ApplyMoveCommand<Object> command,
  ) async {
    final result = await next.execute(command);
    final turn = result.fold((_) => null, (turn) => turn);
    if (turn != null) {
      await _journal.record(
        AppliedMoveStep(details: command.details),
        turn.snapshot.outcome,
      );
    }
    return result;
  }
}

/// Records each accepted undo or redo as [step].
final class JournaledHistoryStep<TCommand>
    extends AspectDecorator<TCommand, Either<GameError, GameSnapshotDto>> {
  JournaledHistoryStep(super.next, this._journal, this._step);

  final GameJournal _journal;
  final SavedGameStep _step;

  @override
  Future<Either<GameError, GameSnapshotDto>> execute(TCommand command) async {
    final result = await next.execute(command);
    final snapshot = result.fold((_) => null, (snapshot) => snapshot);
    if (snapshot != null) await _journal.record(_step, snapshot.outcome);
    return result;
  }
}
