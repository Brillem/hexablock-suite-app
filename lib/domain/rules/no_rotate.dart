import '../core/either.dart';
import '../core/game_error.dart';
import '../pieces/piece.dart';
import 'i_piece_rotation.dart';

/// Forbids rotation: only zero steps keep the piece as it is.
final class NoRotate implements IPieceRotation {
  const NoRotate();

  @override
  Either<GameError, Piece<int>> rotate(Piece<int> piece, int steps) =>
      steps == 0
      ? Right(piece)
      : const Left(GameError('Pieces cannot be rotated'));
}
