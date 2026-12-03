import '../geometry/coordinate.dart';
import 'game_event.dart';

final class TilesMerged extends GameEvent {
  const TilesMerged({required this.value, required this.at});

  final int value;
  final Coordinate at;
}
