import '../events/game_event.dart';

/// Strategy that scores the events of one turn.
abstract interface class IScorePolicy<TContext> {
  int calculateScoreDelta(TContext context, List<GameEvent> events);
}
