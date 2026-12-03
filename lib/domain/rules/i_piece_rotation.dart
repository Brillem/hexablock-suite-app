import '../core/either.dart';
import '../core/game_error.dart';
import '../pieces/piece.dart';

/// Strategy that turns a piece a number of rotation steps.
abstract interface class IPieceRotation {
  /// Returns the piece rotated [steps] times from its current orientation.
  Either<GameError, Piece<int>> rotate(Piece<int> piece, int steps);
}
