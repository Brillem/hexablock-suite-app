import '../core/either.dart';
import '../core/game_error.dart';
import '../game/game_context.dart';
import '../game/game_outcome.dart';
import '../game/turn_step_result.dart';
import '../rules/game_rules.dart';
import 'state_engine.dart';

/// The game accepts moves and can be paused.
final class PlayingState<
  TCellValue,
  TContext extends GameContext<TCellValue, TResult, TContext>,
  TResult,
  TMove
>
    implements StateEngine<TCellValue, TContext, TResult, TMove> {
  const PlayingState();

  @override
  bool canApplyMovement() => true;

  @override
  Either<GameError, TurnStepResult<TContext>> applyMovement(
    TMove move,
    GameRules<TCellValue, TContext, TResult, TMove> rules,
    TContext context,
  ) => rules.applyMovement(context, move);

  @override
  Either<GameError, TResult> getEndGameResult(
    GameOutcome outcome,
    TContext context,
  ) => const Left(GameError('The game has not ended'));

  @override
  bool pauseGame() => true;

  @override
  bool resumeGame() => false;
}
