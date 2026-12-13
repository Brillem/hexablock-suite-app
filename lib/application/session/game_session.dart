import 'dart:async';

import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../../domain/engine/game_engine.dart';
import '../../domain/game/game_context.dart';
import '../../domain/game/game_outcome.dart';
import '../dtos/snapshot_dtos.dart';
import '../ports/i_game_session.dart';
import '../ports/i_mappers.dart';

/// The application side of one game: maps moves in and snapshots out.
final class GameSession<
  TCellValue,
  TContext extends GameContext<TCellValue, TResult, TContext>,
  TResult,
  TMove
>
    implements IGameSession {
  GameSession({
    required this._engine,
    required this._moves,
    required this._snapshotOf,
    required this._events,
    this._onFinished,
  });

  final GameEngine<TCellValue, TContext, TResult, TMove> _engine;
  final IMoveMapper<TMove> _moves;
  final GameSnapshotDto Function(TContext context) _snapshotOf;
  final IEventMapper _events;
  final FutureOr<void> Function(TResult result)? _onFinished;

  /// The snapshot of the confirmed context.
  GameSnapshotDto current() => _project(_engine.currentContext);

  @override
  Either<GameError, MoveResultDto> apply(Object details) =>
      _moves.toMove(details).flatMap(_engine.applyMovement).map((turn) {
        if (_engine.outcome != GameOutcome.playing) {
          _engine.getEndGameResult().fold((_) {}, (r) => _onFinished?.call(r));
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

  @override
  Future<void> saveProgressSoFar() async {
    if (_engine.outcome != GameOutcome.playing) return;
    final onFinished = _onFinished;
    if (onFinished == null) return;
    final result = _engine.currentContext.getProgressSoFar();
    if (result case Right(:final value)) await onFinished(value);
  }

  GameSnapshotDto _project(TContext context) => _snapshotOf(context).withStatus(
    outcome: _engine.outcome,
    canUndo: _engine.canUndo,
    canRedo: _engine.canRedo,
  );
}
