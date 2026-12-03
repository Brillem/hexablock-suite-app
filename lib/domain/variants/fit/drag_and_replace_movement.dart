import '../../core/either.dart';
import '../../core/game_error.dart';
import '../../game/turn_step_result.dart';
import '../../moves/fit_move.dart';
import '../../rules/i_piece_rotation.dart';
import '../../rules/movement.dart';
import 'fit_context.dart';

/// Places, rotates and removes Fit pieces by applying the move's plan.
final class DragAndReplaceMovement
    implements Movement<int, FitContext, FitMove> {
  const DragAndReplaceMovement(this._rotation);

  final IPieceRotation _rotation;

  IPieceRotation get rotation => _rotation;

  @override
  bool isValid(FitContext context, FitMove move) =>
      move.plan(context, _rotation).isRight;

  @override
  Either<GameError, TurnStepResult<FitContext>> applyMovement(
    FitContext context,
    FitMove move,
  ) => move
      .plan(context, _rotation)
      .map(
        (plan) => TurnStepResult(context: context.applyPlan(plan), events: []),
      );
}
