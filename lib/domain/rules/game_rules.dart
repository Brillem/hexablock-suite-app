import '../core/either.dart';
import '../core/game_error.dart';
import '../events/game_event.dart';
import '../game/game_context.dart';
import '../game/game_outcome.dart';
import '../game/turn_step_result.dart';
import 'i_resolution_model.dart';
import 'i_score_policy.dart';
import 'movement.dart';

/// Composes the three strategies of a variant into one turn.
///
/// The rules keep no state: every call receives the context to work on.
final class GameRules<
  TCellValue,
  TContext extends GameContext<TCellValue, TResult, TContext>,
  TResult,
  TMove
> {
  GameRules({
    required this._movement,
    required this._resolutionModel,
    required this._scorePolicy,
  });

  final Movement<TCellValue, TContext, TMove> _movement;
  final IResolutionModel<TCellValue, TContext> _resolutionModel;
  final IScorePolicy<TContext> _scorePolicy;

  /// Applies the move, resolves the board and scores both sets of events.
  ///
  /// Returns the scored context with the events of the whole turn.
  Either<GameError, TurnStepResult<TContext>> applyMovement(
    TContext context,
    TMove move,
  ) => _movement.applyMovement(context, move).map((moved) {
    final resolved = _resolutionModel.checkResolution(moved.context);
    final events = [...moved.events, ...resolved.events];
    return TurnStepResult(
      context: changeScore(resolved.context, events),
      events: events,
    );
  });

  bool checkMovement(TContext context, TMove move) =>
      _movement.isValid(context, move);

  TurnStepResult<TContext> checkResolution(TContext context) =>
      _resolutionModel.checkResolution(context);

  GameOutcome checkEndGame(TContext context) =>
      _resolutionModel.checkEndGame(context);

  /// Applies the score delta of [events] once and returns the context.
  TContext changeScore(TContext context, List<GameEvent> events) {
    context.addScoreDelta(_scorePolicy.calculateScoreDelta(context, events));
    return context;
  }
}
