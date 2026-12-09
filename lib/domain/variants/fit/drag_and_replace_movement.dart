import '../../core/either.dart';
import '../../core/game_error.dart';
import '../../events/piece_placed.dart';
import '../../game/turn_step_result.dart';
import '../../moves/fit_move.dart';
import '../../rules/i_piece_rotation.dart';
import '../../rules/movement.dart';
import 'fit_context.dart';
import 'i_elapsed_time.dart';

/// Places, rotates and removes Fit pieces by applying the move's plan.
final class DragAndReplaceMovement
    implements Movement<int, FitContext, FitMove> {
  const DragAndReplaceMovement(
    this._rotation, {
    this._elapsedTime = const NoElapsedTime(),
  });

  final IPieceRotation _rotation;
  final IElapsedTime _elapsedTime;

  IPieceRotation get rotation => _rotation;

  @override
  bool isValid(FitContext context, FitMove move) =>
      move.plan(context, _rotation).isRight;

  @override
  Either<GameError, TurnStepResult<FitContext>> applyMovement(
    FitContext context,
    FitMove move,
  ) => move.plan(context, _rotation).map((plan) {
    // The time is updated before scoring, like the move counter.
    context.setElapsedTime(_elapsedTime.elapsedSeconds());
    // A placement or a move writes the piece cells; a removal only clears
    // them. Both writing moves report the piece as placed.
    final placed = plan.writes.values.where((value) => value != null).length;
    return TurnStepResult(
      context: context.applyPlan(plan),
      events: [if (placed > 0) PiecePlaced(numberOfCells: placed)],
    );
  });
}
