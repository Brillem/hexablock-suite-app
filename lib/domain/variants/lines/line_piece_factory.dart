import '../../cells/color.dart';
import '../../geometry/coordinate.dart';
import '../../geometry/hex_coord.dart';
import '../../pieces/piece.dart';
import '../../pieces/piece_factory.dart';

/// Builds Lines polyhexes of one to five cells with a random rotation.
final class LinePieceFactory extends PieceFactory<Color> {
  LinePieceFactory(super.geometry);

  static const _shapes = <List<HexCoord>>[
    [HexCoord(0, 0)],
    [HexCoord(0, 0), HexCoord(1, 0)],
    [HexCoord(0, 0), HexCoord(1, 0), HexCoord(2, 0)],
    [HexCoord(0, 0), HexCoord(1, 0), HexCoord(0, 1)],
    [HexCoord(0, 0), HexCoord(1, 0), HexCoord(1, 1)],
    [HexCoord(0, 0), HexCoord(1, 0), HexCoord(2, 0), HexCoord(3, 0)],
    [HexCoord(0, 0), HexCoord(1, 0), HexCoord(0, 1), HexCoord(1, 1)],
    [HexCoord(0, 0), HexCoord(1, 0), HexCoord(2, 0), HexCoord(2, -1)],
    [HexCoord(0, 0), HexCoord(1, 0), HexCoord(1, -1), HexCoord(2, -1)],
    [
      HexCoord(0, 0),
      HexCoord(1, 0),
      HexCoord(2, 0),
      HexCoord(3, 0),
      HexCoord(4, 0),
    ],
    [
      HexCoord(0, 0),
      HexCoord(1, 0),
      HexCoord(2, 0),
      HexCoord(0, 1),
      HexCoord(2, -1),
    ],
  ];

  @override
  Piece<Color> createPiece(int value) {
    final shape = _shapes[value % _shapes.length];
    final steps = (value ~/ _shapes.length) % geometry.getRotationSteps();
    final colorIndex =
        (value ~/ (_shapes.length * geometry.getRotationSteps())) %
        Color.values.length;
    return Piece<Color>(
      id: nextId(),
      anchor: const HexCoord(0, 0),
      value: Color.values[colorIndex],
      components: <Coordinate>[
        for (final cell in shape) geometry.rotate(cell, steps),
      ],
    );
  }
}
