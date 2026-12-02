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

final class LinealIterator extends BoardIterator {
  LinealIterator(super.positions, super.geometry, this._direction) {
    _requireDirection(_direction);
  }

  Coordinate _direction;
  Coordinate? _last;
  Coordinate? _next;
  int _stepsRemaining = 0;
  late final int _maximumSteps = _findMaximumSteps();

  @override
  bool hasNext() => _next != null;

  @override
  Coordinate getNext() {
    final position = _next;
    if (position == null) throw StateError('No next position');
    _last = position;
    _next = _findNext(position);
    return position;
  }

  @override
  void setDirection(Coordinate direction) {
    _requireDirection(direction);
    if (_direction == direction) return;
    _direction = direction;
    final last = _last;
    if (last != null) {
      _stepsRemaining = _maximumSteps;
      _next = _findNext(last);
    }
  }

  @override
  void setActualCoord(Coordinate coord) {
    _requirePosition(coord);
    _stepsRemaining = _maximumSteps;
    _last = null;
    _next = coord;
  }

  Coordinate? _findNext(Coordinate start) {
    var position = start;
    while (_stepsRemaining > 0) {
      final next = position.calculatePosition(_direction);
      if (next == position) throw StateError('Direction does not advance');
      position = next;
      _stepsRemaining--;
      if (_positions.contains(position)) return position;
    }
    return null;
  }

  int _findMaximumSteps() {
    for (final position in _positions) {
      if (!_geometry.getCellsInRadius(position, 0).contains(position)) {
        throw ArgumentError.value(position, 'position', 'Unknown geometry');
      }
    }

    final center = _positions.first;
    var radius = 0;
    var previousCount = 0;
    while (true) {
      final covered = _geometry.getCellsInRadius(center, radius).toSet();
      if (_positions.every(covered.contains)) {
        // Two cells within this radius are at most twice that far apart.
        return radius * 2;
      }
      if (covered.length <= previousCount) {
        throw StateError('Geometry cannot reach every board position');
      }
      previousCount = covered.length;
      final largerRadius = radius == 0 ? 1 : radius * 2;
      if (largerRadius <= radius) throw StateError('Board radius is too large');
      radius = largerRadius;
    }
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
