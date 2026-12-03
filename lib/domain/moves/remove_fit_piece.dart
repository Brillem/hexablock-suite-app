import '../core/either.dart';
import '../core/game_error.dart';
import '../rules/i_piece_rotation.dart';
import '../variants/fit/fit_context.dart';
import 'fit_move.dart';
import 'fit_move_plan.dart';

/// Takes a placed piece off the board, keeping its orientation.
final class RemoveFitPiece extends FitMove {
  const RemoveFitPiece({required int pieceId}) : super(pieceId);

  @override
  Either<GameError, FitMovePlan> plan(
    FitContext context,
    IPieceRotation rotation,
  ) {
    final piece = context.findPiece(pieceId);
    final cells = context.findOccupiedCells(pieceId);
    if (piece == null || cells.isEmpty) {
      return const Left(GameError('The piece is not on the board'));
    }
    return Right(
      FitMovePlan(
        pieceId: pieceId,
        pieceAfter: piece,
        writes: {for (final cell in cells) cell: null},
      ),
    );
  }
}
