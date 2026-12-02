import '../geometry/coordinate.dart';

final class PlacePiece {
  const PlacePiece({required this.pieceId, required this.anchor});

  final int pieceId;
  final Coordinate anchor;
}
