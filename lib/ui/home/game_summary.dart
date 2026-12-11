import '../../application/dtos/level_dtos.dart';
import '../../domain/progress/progress_entry.dart';

/// What a Home game card shows, derived only from progress the app stores.
sealed class GameSummary {
  const GameSummary();

  /// Whether the player never finished a run or a level of this game.
  bool get neverPlayed;

  /// The progress bar fill, from 0 to 1.
  double get progress;
}

/// Lines and Merge: the best final score of any run.
///
/// TODO(team): Merge's card shows BEST TILE in the design, but the app does
/// not store the best tile yet (pending team decision), so it shows the best
/// score instead.
final class ScoreSummary extends GameSummary {
  const ScoreSummary({required this.best, required this.target});

  /// Summarizes [progress]; [target] is the score that fills the bar.
  factory ScoreSummary.from(ProgressInfo progress, {required int target}) {
    int? best;
    for (final entry in progress.entries) {
      if (entry case ScoreEntry(:final points)) {
        if (best == null || points > best) best = points;
      }
    }
    return ScoreSummary(best: best, target: target);
  }

  /// The best score, or null before the first finished run.
  final int? best;
  final int target;

  @override
  bool get neverPlayed => best == null;

  @override
  double get progress =>
      best == null || target <= 0 ? 0 : (best! / target).clamp(0, 1);
}

/// Fit and Sort: stars and cleared levels over the level list.
final class LevelsSummary extends GameSummary {
  const LevelsSummary({
    required this.stars,
    required this.cleared,
    required this.total,
    required this.rated,
  });

  /// Summarizes the level list; [rated] tells whether the mode gives stars.
  factory LevelsSummary.from(
    List<LevelEntryDto> levels, {
    required bool rated,
  }) {
    var stars = 0;
    var cleared = 0;
    for (final level in levels) {
      stars += level.stars ?? 0;
      if (level.completed) cleared++;
    }
    return LevelsSummary(
      stars: stars,
      cleared: cleared,
      total: levels.length,
      rated: rated,
    );
  }

  static const starsPerLevel = 3;

  final int stars;
  final int cleared;
  final int total;

  /// Whether levels are rated with stars. Only Fit stores stars today.
  ///
  /// TODO(team): the design shows stars for Sort too; Sort stores only the
  /// moves of a cleared level, so its card shows cleared levels instead.
  final bool rated;

  int get maxStars => total * starsPerLevel;

  @override
  bool get neverPlayed => cleared == 0;

  @override
  double get progress {
    if (total == 0) return 0;
    return rated ? stars / maxStars : cleared / total;
  }
}
