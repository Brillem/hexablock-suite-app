import '../geometry/coordinate.dart';
import '../geometry/i_geometry.dart';

abstract class BoardIterator {
  BoardIterator(Iterable<Coordinate> positions, this._geometry)
    : _positions = Set.unmodifiable(positions);

  final Set<Coordinate> _positions;
  final IGeometry _geometry;

  bool hasNext();

  Coordinate getNext();

  void setDirection(Coordinate direction);

  void setActualCoord(Coordinate coord);

  void _requirePosition(Coordinate coord) {
    if (!_positions.contains(coord)) {
      throw ArgumentError.value(
        coord,
        'coord',
        'Position is outside the board',
      );
    }
  }

  void _requireDirection(Coordinate direction) {
    if (!_geometry.getDirections().contains(direction)) {
      throw ArgumentError.value(direction, 'direction', 'Unknown direction');
    }
  }
}

/// Walks the board in one direction from the current coordinate.
///
/// The walk stops at the first coordinate outside the board, so a hole in a
/// custom board ends the line instead of being skipped.
final class LinealIterator extends BoardIterator {
  LinealIterator(super.positions, super.geometry, this._direction) {
    _requireDirection(_direction);
  }

  Coordinate _direction;
  Coordinate? _last;
  Coordinate? _next;

  @override
  bool hasNext() => _next != null;

  @override
  Coordinate getNext() {
    final position = _next;
    if (position == null) throw StateError('No next position');
    _last = position;
    _next = _step(position);
    return position;
  }

  @override
  void setDirection(Coordinate direction) {
    _requireDirection(direction);
    _direction = direction;
    final last = _last;
    if (last != null) _next = _step(last);
  }

  @override
  void setActualCoord(Coordinate coord) {
    _requirePosition(coord);
    _last = null;
    _next = coord;
  }

  Coordinate? _step(Coordinate from) {
    final next = from.calculatePosition(_direction);
    return _positions.contains(next) ? next : null;
  }
}

final class NeighborhoodIterator extends BoardIterator {
  NeighborhoodIterator(super.positions, super.geometry, Coordinate start) {
    setActualCoord(start);
  }

  late Coordinate _actualCoord;
  Coordinate? _direction;
  List<Coordinate> _actualNeighbors = [];
  int _nextIndex = 0;

  @override
  bool hasNext() => _nextIndex < _actualNeighbors.length;

  @override
  Coordinate getNext() {
    if (!hasNext()) throw StateError('No next position');
    return _actualNeighbors[_nextIndex++];
  }

  @override
  void setDirection(Coordinate direction) {
    _requireDirection(direction);
    _direction = direction;
    _reset();
  }

  @override
  void setActualCoord(Coordinate coord) {
    _requirePosition(coord);
    _actualCoord = coord;
    _reset();
  }

  void _reset() {
    final neighbors = _geometry.getNeighbors(_actualCoord);
    final direction = _direction;
    final firstIndex = direction == null
        ? 0
        : neighbors.indexOf(_actualCoord.calculatePosition(direction));
    final ordered = firstIndex > 0
        ? [...neighbors.skip(firstIndex), ...neighbors.take(firstIndex)]
        : neighbors;
    _actualNeighbors = ordered.where(_positions.contains).toList();
    _nextIndex = 0;
  }
}
