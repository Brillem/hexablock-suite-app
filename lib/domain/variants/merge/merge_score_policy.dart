import '../../events/game_event.dart';
import '../../events/tiles_merged.dart';
import '../../rules/i_score_policy.dart';
import 'merge_context.dart';

/// Scores the value of every tile created by a merge.
final class MergeScorePolicy implements IScorePolicy<MergeContext> {
  const MergeScorePolicy();

  @override
  int calculateScoreDelta(MergeContext context, List<GameEvent> events) =>
      events.whereType<TilesMerged>().fold<int>(
        0,
        (sum, event) => sum + event.value,
      );
}
