import '../geometry/coordinate.dart';

abstract interface class IBoardValueSource<TCellValue> {
  Map<Coordinate, TCellValue> generate(List<Coordinate> cells, int seed);
}
