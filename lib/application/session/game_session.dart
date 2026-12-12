import 'dart:async';

import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../../domain/engine/game_engine.dart';
import '../../domain/game/game_context.dart';
import '../../domain/game/game_outcome.dart';
import '../dtos/command_dtos.dart';
import '../dtos/snapshot_dtos.dart';
import '../ports/i_game_session.dart';
import '../ports/i_mappers.dart';
import '../use_cases/save_progress_use_case.dart';

/// Owns one engine and projects the confirmed game state for the UI.
final class GameSession<
  TDetails extends StartGameInput,
  TCellValue,
  TContext extends GameContext<TCellValue, TResult, TContext>,
  TConfig,
  TResult,
  TMove
>
    implements IGameSession<TMove> {
  GameSession({
    required this._engine,
    required this._input,
    required this._mapper,
    required this._events,
    this._saveProgress,
  });

  @override
  final id = GameSessionId();
  final GameEngine<TCellValue, TContext, TResult, TMove> _engine;
  final TDetails _input;
  final IStartGameMapper<TDetails, TContext, TConfig> _mapper;
  final IEventMapper _events;
  final SaveProgressUseCase<TResult>? _saveProgress;

  GameSnapshotDto current() => _project(_engine.currentContext);

  @override
  Either<GameError, MoveResultDto> apply(TMove move) =>
      _engine.applyMovement(move).map((turn) {
        final saveProgress = _saveProgress;
        if (saveProgress != null && _engine.outcome != GameOutcome.playing) {
          _engine.getEndGameResult().fold(
            (_) {},
            (result) => unawaited(saveProgress.execute(_input.mode, result)),
          );
        }
        return MoveResultDto(
          snapshot: _project(turn.context),
          events: _events.toView(turn.events),
        );
      });

  @override
  Either<GameError, GameSnapshotDto> undo() => _engine.undo().map(_project);

  @override
  Either<GameError, GameSnapshotDto> redo() => _engine.redo().map(_project);

  GameSnapshotDto _project(TContext context) => _mapper
      .toView(_input, context)
      .snapshot
      .withStatus(
        outcome: _engine.outcome,
        canUndo: _engine.canUndo,
        canRedo: _engine.canRedo,
      );
}
