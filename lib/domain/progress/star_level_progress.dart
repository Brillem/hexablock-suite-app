import '../game/game_outcome.dart';
import 'i_progress_model.dart';
import 'progress_entry.dart';
import 'results.dart';

/// Fit turns the final score into stars, only on victory.
final class StarLevelProgress implements IProgressModel<FitResult> {
  const StarLevelProgress();

  static const threeStarScore = 85;
  static const twoStarScore = 55;

  @override
  LevelRated? translate(FitResult result) {
    if (result.outcome != GameOutcome.victory) return null;
    final stars = result.finalScore >= threeStarScore
        ? 3
        : result.finalScore >= twoStarScore
        ? 2
        : 1;
    return LevelRated(levelId: result.levelId, stars: stars);
  }
}
