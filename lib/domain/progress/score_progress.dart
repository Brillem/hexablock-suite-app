import 'i_progress_model.dart';
import 'progress_entry.dart';
import 'results.dart';

/// Lines and Merge store the final score, even after a defeat; Merge also
/// stores its best tile.
final class ScoreProgress implements IProgressModel<ScoreResult> {
  const ScoreProgress();

  @override
  ScoreEntry translate(ScoreResult result) =>
      ScoreEntry(points: result.finalScore, bestTile: result.bestTile);
}
