import '../cells/color.dart';
import '../geometry/coordinate.dart';
import 'game_event.dart';

/// A Sort stack reached ten tiles of one color and left the board.
final class StackCompleted extends GameEvent {
  const StackCompleted({required this.color, required this.at});

  final Color color;
  final Coordinate at;
}
