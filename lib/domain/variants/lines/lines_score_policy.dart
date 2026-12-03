import '../../events/game_event.dart';
import '../../events/line_cleared.dart';
import '../../events/piece_placed.dart';
import '../../rules/i_score_policy.dart';
import 'lines_context.dart';

/// Placed cells plus a line bonus multiplied by the combo and the streak.
final class LinesScorePolicy implements IScorePolicy<LinesContext> {
  const LinesScorePolicy({this.pointsPerCell = 1, this.lineBonus = 10});

  final int pointsPerCell;
  final int lineBonus;

  @override
  int calculateScoreDelta(LinesContext context, List<GameEvent> events) {
    final placed = events.whereType<PiecePlaced>().fold<int>(
      0,
      (sum, event) => sum + event.numberOfCells,
    );
    final lines = events.whereType<LineCleared>().length;
    final streak = context.streak < 1 ? 1 : context.streak;
    return placed * pointsPerCell + lines * lineBonus * lines * streak;
  }
}
