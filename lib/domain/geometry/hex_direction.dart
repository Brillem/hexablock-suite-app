import 'hex_coord.dart';

enum HexDirection {
  right(HexCoord(1, 0)),
  downRight(HexCoord(0, 1)),
  downLeft(HexCoord(-1, 1)),
  left(HexCoord(-1, 0)),
  upLeft(HexCoord(0, -1)),
  upRight(HexCoord(1, -1));

  const HexDirection(this.offset);

  final HexCoord offset;
}
