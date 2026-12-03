import 'coordinate.dart';

final class HexCoord extends Coordinate {
  const HexCoord(this.q, this.r) : super('$q,$r');

  final int q;
  final int r;

  @override
  HexCoord calculatePosition(Coordinate coord) {
    if (coord is! HexCoord) {
      throw ArgumentError.value(coord, 'coord', 'Expected a hex coordinate');
    }
    return HexCoord(q + coord.q, r + coord.r);
  }
}
