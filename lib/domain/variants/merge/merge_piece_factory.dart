import '../../geometry/coordinate.dart';
import '../../geometry/hex_coord.dart';
import '../../pieces/piece.dart';
import '../../pieces/piece_factory.dart';

/// Builds the one-cell tiles of Hexa Merge: a 2 (90%) or a 4 (10%).
final class MergePieceFactory extends PieceFactory<int> {
  MergePieceFactory(super.geometry);

  @override
  Piece<int> createPiece(int value) => Piece<int>(
    id: nextId(),
    anchor: const HexCoord(0, 0),
    value: value % 10 == 0 ? 4 : 2,
    components: const <Coordinate>[HexCoord(0, 0)],
  );
}
