import '../geometry/coordinate.dart';
import '../geometry/i_geometry.dart';
import 'board_iterator.dart';

abstract interface class IBoard<TCellValue> {
  BoardIterator getNeighborhoodIterator(Coordinate start, IGeometry geometry);

  BoardIterator getLinealIterator(Coordinate direction, IGeometry geometry);

  IBoard<TCellValue> clone();

  List<Coordinate> getPositions();

  TCellValue? getValue(Coordinate coord);

  void setValue(Coordinate coord, TCellValue? value);
}
