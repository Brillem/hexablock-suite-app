import '../geometry/i_geometry.dart';
import 'piece.dart';

/// Creates the pieces of a variant from a generated number.
///
/// The number selects shape, rotation and value, so a seeded source yields a
/// reproducible sequence of pieces.
abstract class PieceFactory<TCellValue> {
  PieceFactory(this.geometry);

  final IGeometry geometry;
  int _nextId = 1;

  Piece<TCellValue> createPiece(int value);

  /// Returns a new piece ID, unique for this factory.
  int nextId() => _nextId++;
}
