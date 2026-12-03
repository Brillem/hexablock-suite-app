import '../events/game_event.dart';

final class TurnStepResult<TContext> {
  TurnStepResult({required this.context, required Iterable<GameEvent> events})
    : events = List.unmodifiable(events);

  final TContext context;
  final List<GameEvent> events;
}
