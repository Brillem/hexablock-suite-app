import 'coordinate.dart';

abstract interface class IGeometry {
  List<Coordinate> getDirections();

  List<Coordinate> getNeighbors(Coordinate coord);

  List<Coordinate> getAxes();

  Coordinate rotate(Coordinate offset, int steps);

  int getRotationSteps();

  List<Coordinate> getCellsInRadius(Coordinate center, int radius);
}
