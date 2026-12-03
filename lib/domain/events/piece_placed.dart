import 'game_event.dart';

final class PiecePlaced extends GameEvent {
  const PiecePlaced({required this.numberOfCells});

  final int numberOfCells;
}
