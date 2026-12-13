import 'game_event.dart';

/// The run reached its goal tile for the first time; play goes on.
final class GoalReached extends GameEvent {
  const GoalReached({required this.value});

  /// The goal tile value that was reached.
  final int value;
}
