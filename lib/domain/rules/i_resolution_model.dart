import '../game/game_outcome.dart';
import '../game/turn_step_result.dart';

/// Strategy that resolves the board after a move and decides the outcome.
abstract interface class IResolutionModel<TCellValue, TContext> {
  TurnStepResult<TContext> checkResolution(TContext context);

  GameOutcome checkEndGame(TContext context);
}
