import '../game/game_outcome.dart';
import '../game/level_id.dart';

/// Final result of an endless run (Lines and Merge).
final class ScoreResult {
  const ScoreResult({required this.finalScore, this.bestTile});

  final int finalScore;

  /// Merge only: the highest tile on the board when the run ended.
  final int? bestTile;
}

/// Final result of a Sort level attempt.
final class SortResult {
  const SortResult({
    required this.levelId,
    required this.outcome,
    required this.moves,
  });

  final LevelID levelId;
  final GameOutcome outcome;
  final int moves;
}

/// Final result of a Fit level attempt.
final class FitResult {
  const FitResult({
    required this.levelId,
    required this.outcome,
    required this.finalScore,
  });

  final LevelID levelId;
  final GameOutcome outcome;
  final int finalScore;
}
