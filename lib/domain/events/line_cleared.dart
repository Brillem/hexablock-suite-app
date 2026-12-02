import '../geometry/coordinate.dart';
import 'game_event.dart';

final class LineCleared extends GameEvent {
  LineCleared({required Iterable<Coordinate> cells})
    : cells = List.unmodifiable(cells);

  final List<Coordinate> cells;
}
