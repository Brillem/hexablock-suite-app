import '../core/either.dart';
import '../core/game_error.dart';
import '../game/game_context.dart';
import '../game/game_outcome.dart';
import '../game/turn_step_result.dart';
import '../rules/game_rules.dart';
import 'state_engine.dart';

/// A turn is being resolved: every request waits for it.
final class ResolvingState<
  TCellValue,
  TContext extends GameContext<TCellValue, TResult, TContext>,
  TResult,
  TMove
>
    implements StateEngine<TCellValue, TContext, TResult, TMove> {
  const ResolvingState();

  @override
  bool canApplyMovement() => false;

  @override
  Either<GameError, TurnStepResult<TContext>> applyMovement(
    TMove move,
    GameRules<TCellValue, TContext, TResult, TMove> rules,
    TContext context,
  ) => const Left(GameError('The turn is still resolving'));

  @override
  Either<GameError, TResult> getEndGameResult(
    GameOutcome outcome,
    TContext context,
  ) => const Left(GameError('The turn is still resolving'));

  @override
  bool pauseGame() => false;

  @override
  bool resumeGame() => false;
}
