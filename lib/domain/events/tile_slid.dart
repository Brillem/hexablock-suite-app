import '../geometry/coordinate.dart';
import 'game_event.dart';

/// A Merge tile of [value] slid from [from] to [to], before any fusion.
final class TileSlid extends GameEvent {
  const TileSlid({required this.from, required this.to, required this.value});

  final Coordinate from;
  final Coordinate to;
  final int value;
}
