import '../../events/game_event.dart';
import '../../events/stack_completed.dart';
import '../../rules/i_score_policy.dart';
import 'sort_context.dart';

/// One point per completed stack.
final class SortScorePolicy implements IScorePolicy<SortContext> {
  const SortScorePolicy({this.pointsPerStack = 1});

  final int pointsPerStack;

  @override
  int calculateScoreDelta(SortContext context, List<GameEvent> events) =>
      events.whereType<StackCompleted>().length * pointsPerStack;
}
