import '../core/either.dart';
import '../core/game_error.dart';
import '../geometry/coordinate.dart';
import '../rules/i_piece_rotation.dart';
import '../variants/fit/fit_context.dart';
import 'fit_move.dart';
import 'fit_move_plan.dart';

/// Shifts a placed piece by [offset], keeping its orientation, in one move.
///
/// The piece may slide over its own cells; every new cell must be on the
/// figure and either empty or already covered by this piece. A shift that
/// leaves the piece where it is is rejected, so it never costs a move.
final class MoveFitPiece extends FitMove {
  const MoveFitPiece({required int pieceId, required this.offset})
    : super(pieceId);

  final Coordinate offset;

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
    final targets = [for (final cell in cells) cell.calculatePosition(offset)];
    final own = cells.toSet();
    if (own.containsAll(targets)) {
      return const Left(GameError('The piece would not move'));
    }
    if (!context.canOccupy(targets.where((cell) => !own.contains(cell)))) {
      return const Left(GameError('The piece does not fit there'));
    }
    return Right(
      FitMovePlan(
        pieceId: pieceId,
        pieceAfter: piece,
        // Clears come first, so a cell the piece keeps ends up written.
        writes: {
          for (final cell in cells) cell: null,
          for (final cell in targets) cell: pieceId,
        },
      ),
    );
  }
}
