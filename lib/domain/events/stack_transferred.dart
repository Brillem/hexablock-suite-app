import '../cells/color.dart';
import '../geometry/coordinate.dart';
import 'game_event.dart';

/// [amount] tiles of [color] moved from the Sort stack at [from] onto [to].
final class StackTransferred extends GameEvent {
  const StackTransferred({
    required this.from,
    required this.to,
    required this.color,
    required this.amount,
  });

  final Coordinate from;
  final Coordinate to;
  final Color color;
  final int amount;
}
