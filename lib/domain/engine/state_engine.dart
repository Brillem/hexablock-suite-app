import '../core/either.dart';
import '../core/game_error.dart';
import '../game/game_context.dart';
import '../game/game_outcome.dart';
import '../rules/game_rules.dart';

/// State pattern: what the engine allows in each phase of a game.
abstract interface class StateEngine<
  TCellValue,
  TContext extends GameContext<TCellValue, TResult, TContext>,
  TResult,
  TMove
> {
  bool canApplyMovement();

  Either<GameError, TContext> applyMovement(
    TMove move,
    GameRules<TCellValue, TContext, TMove> rules,
    TContext context,
  );

  Either<GameError, TResult> getEndGameResult(
    GameOutcome outcome,
    TContext context,
  );

  bool pauseGame();

  bool resumeGame();
}
