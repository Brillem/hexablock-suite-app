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

/// Lines and Merge: the best final score of any run, and Merge's best tile.
final class ScoreSummary extends GameSummary {
  const ScoreSummary({required this.best, required this.target, this.bestTile});

  /// Summarizes [progress]; [target] is the score that fills the bar.
  factory ScoreSummary.from(ProgressInfo progress, {required int target}) {
    int? best;
    int? bestTile;
    for (final entry in progress.entries) {
      if (entry case ScoreEntry(:final points, bestTile: final tile)) {
        if (best == null || points > best) best = points;
        if (tile != null && (bestTile == null || tile > bestTile)) {
          bestTile = tile;
        }
      }
    }
    return ScoreSummary(best: best, target: target, bestTile: bestTile);
  }

  /// The best score, or null before the first finished run.
  final int? best;
  final int target;

  /// Merge only: the highest tile ever reached, or null when none was
  /// stored (Lines, or Merge runs saved before best tiles were kept).
  final int? bestTile;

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
