import '../core/either.dart';
import '../core/game_error.dart';
import '../game/turn_step_result.dart';

/// Strategy that validates and applies a player's move.
///
/// [applyMovement] receives the turn context owned by the engine and may
/// modify it before returning it with the events of the move.
abstract interface class Movement<TCellValue, TContext, TMove> {
  bool isValid(TContext context, TMove move);

  Either<GameError, TurnStepResult<TContext>> applyMovement(
    TContext context,
    TMove move,
  );
}
