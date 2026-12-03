import '../../geometry/hex_coord.dart';
import '../../pieces/piece.dart';
import '../../pieces/piece_factory.dart';

/// Minimal Fit factory: level pieces come from the level definition.
final class FitPieceFactory extends PieceFactory<int> {
  FitPieceFactory(super.geometry);

  /// Builds a single-cell piece whose ID and value are [value].
  @override
  Piece<int> createPiece(int value) => Piece<int>(
    id: value,
    anchor: const HexCoord(0, 0),
    value: value,
    components: const [HexCoord(0, 0)],
  );
}
