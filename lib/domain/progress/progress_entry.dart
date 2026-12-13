import '../game/level_id.dart';

/// One progress record of a player.
sealed class ProgressEntry {
  const ProgressEntry();
}

/// Final score of a Lines or Merge run.
final class ScoreEntry extends ProgressEntry {
  const ScoreEntry({required this.points, this.bestTile});

  final int points;

  /// Merge only: the highest tile reached in the run.
  final int? bestTile;
}

/// A Sort level completed with a number of moves.
final class LevelCompleted extends ProgressEntry {
  const LevelCompleted({required this.levelId, required this.moves});

  final LevelID levelId;
  final int moves;
}

/// A Fit level completed with a star rating.
final class LevelRated extends ProgressEntry {
  const LevelRated({required this.levelId, required this.stars});

  final LevelID levelId;
  final int stars;
}

/// The stored progress of a player in one mode.
final class ProgressInfo {
  ProgressInfo({required Iterable<ProgressEntry> entries})
    : entries = List.unmodifiable(entries);

  final List<ProgressEntry> entries;
}
