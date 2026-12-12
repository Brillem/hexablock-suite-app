import '../core/either.dart';
import '../core/game_error.dart';
import '../game/game_context.dart';
import '../game/game_outcome.dart';
import '../game/turn_step_result.dart';
import '../rules/game_rules.dart';
import 'state_engine.dart';

/// The player won: only the final result is available.
final class VictoryState<
  TCellValue,
  TContext extends GameContext<TCellValue, TResult, TContext>,
  TResult,
  TMove
>
    implements StateEngine<TCellValue, TContext, TResult, TMove> {
  const VictoryState();

  @override
  bool canApplyMovement() => false;

  @override
  Either<GameError, TurnStepResult<TContext>> applyMovement(
    TMove move,
    GameRules<TCellValue, TContext, TResult, TMove> rules,
    TContext context,
  ) => const Left(GameError('The game does not accept moves now'));

  @override
  Either<GameError, TResult> getEndGameResult(
    GameOutcome outcome,
    TContext context,
  ) => context.getEndGameResult(outcome);

  @override
  bool pauseGame() => false;

  @override
  bool resumeGame() => false;
}
