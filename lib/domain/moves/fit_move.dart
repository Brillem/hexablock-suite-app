import '../core/either.dart';
import '../core/game_error.dart';
import '../rules/i_piece_rotation.dart';
import '../variants/fit/fit_context.dart';
import 'fit_move_plan.dart';

/// A Hexa Fit move on one piece; each subclass plans its own board writes.
abstract class FitMove {
  const FitMove(this.pieceId);

  final int pieceId;

  /// Computes the writes of this move without modifying [context].
  Either<GameError, FitMovePlan> plan(
    FitContext context,
    IPieceRotation rotation,
  );
}
