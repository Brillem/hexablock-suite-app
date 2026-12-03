import '../core/either.dart';
import '../core/game_error.dart';
import '../geometry/i_geometry.dart';
import '../pieces/piece.dart';
import 'i_piece_rotation.dart';

/// Rotates every component of a piece with the board geometry.
final class Rotate implements IPieceRotation {
  const Rotate(this._geometry);

  final IGeometry _geometry;

  @override
  Either<GameError, Piece<int>> rotate(Piece<int> piece, int steps) => Right(
    piece.withComponents([
      for (final component in piece.getComponents())
        _geometry.rotate(component, steps),
    ]),
  );
}
