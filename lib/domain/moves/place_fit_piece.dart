import '../core/either.dart';
import '../core/game_error.dart';
import '../geometry/coordinate.dart';
import '../rules/i_piece_rotation.dart';
import '../variants/fit/fit_context.dart';
import 'fit_move.dart';
import 'fit_move_plan.dart';

/// Rotates an available piece and places it with its pivot on [anchor].
///
/// Rotation and placement count as one move; zero steps keep the current
/// orientation.
final class PlaceFitPiece extends FitMove {
  const PlaceFitPiece({
    required int pieceId,
    required this.anchor,
    this.rotationSteps = 0,
  }) : super(pieceId);

  final Coordinate anchor;
  final int rotationSteps;

  @override
  Either<GameError, FitMovePlan> plan(
    FitContext context,
    IPieceRotation rotation,
  ) {
    final piece = context.findPiece(pieceId);
    if (piece == null) {
      return const Left(GameError('The piece does not exist'));
    }
    if (context.findOccupiedCells(pieceId).isNotEmpty) {
      return const Left(GameError('The piece is already on the board'));
    }
    return rotation.rotate(piece, rotationSteps).flatMap((rotated) {
      final cells = [
        for (final component in rotated.getComponents())
          anchor.calculatePosition(component),
      ];
      if (!context.canOccupy(cells)) {
        return const Left(GameError('The piece does not fit there'));
      }
      return Right(
        FitMovePlan(
          pieceId: pieceId,
          pieceAfter: rotated,
          writes: {for (final cell in cells) cell: pieceId},
        ),
      );
    });
  }
}
