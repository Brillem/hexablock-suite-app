import '../geometry/coordinate.dart';
import '../geometry/i_geometry.dart';
import 'board_iterator.dart';
import 'i_board.dart';

final class GameBoard<TCellValue> implements IBoard<TCellValue> {
  GameBoard(Map<Coordinate, TCellValue?> cells, {required this._copyCellValue})
    : _cells = Map.of(cells);

  final Map<Coordinate, TCellValue?> _cells;
  final TCellValue Function(TCellValue value) _copyCellValue;

  @override
  TCellValue? getValue(Coordinate coord) {
    _requirePosition(coord);
    return _cells[coord];
  }

  @override
  void setValue(Coordinate coord, TCellValue? value) {
    _requirePosition(coord);
    _cells[coord] = value;
  }

  Coordinate getCell(Coordinate coord) {
    for (final position in _cells.keys) {
      if (position == coord) return position;
    }
    throw _positionOutsideBoard(coord);
  }

  void setCell(Coordinate coord) {
    _cells.putIfAbsent(coord, () => null);
  }

  @override
  List<Coordinate> getPositions() => List.unmodifiable(_cells.keys);

  @override
  IBoard<TCellValue> clone() => GameBoard<TCellValue>(
    _cells.map((coord, value) {
      return MapEntry(coord, value == null ? null : _copyCellValue(value));
    }),
    copyCellValue: _copyCellValue,
  );

  @override
  BoardIterator getNeighborhoodIterator(Coordinate start, IGeometry geometry) =>
      NeighborhoodIterator(_cells.keys, geometry, start);

  @override
  BoardIterator getLinealIterator(Coordinate direction, IGeometry geometry) =>
      LinealIterator(_cells.keys, geometry, direction);

  void _requirePosition(Coordinate coord) {
    if (!_cells.containsKey(coord)) throw _positionOutsideBoard(coord);
  }

  ArgumentError _positionOutsideBoard(Coordinate coord) =>
      ArgumentError.value(coord, 'coord', 'Position is outside the board');
}
