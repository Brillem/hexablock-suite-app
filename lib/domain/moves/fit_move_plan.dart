import '../geometry/coordinate.dart';
import '../pieces/piece.dart';

final class FitMovePlan {
  FitMovePlan({
    required this.pieceId,
    required this.pieceAfter,
    required Map<Coordinate, int?> writes,
  }) : writes = Map.unmodifiable(writes);

  final int pieceId;
  final Piece<int> pieceAfter;

  /// A null value clears the cell at that position.
  final Map<Coordinate, int?> writes;
}
