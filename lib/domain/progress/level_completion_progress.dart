import '../game/game_outcome.dart';
import 'i_progress_model.dart';
import 'progress_entry.dart';
import 'results.dart';

/// Sort stores a level only on victory, with its number of moves.
final class LevelCompletionProgress implements IProgressModel<SortResult> {
  const LevelCompletionProgress();

  @override
  LevelCompleted? translate(SortResult result) =>
      result.outcome == GameOutcome.victory
      ? LevelCompleted(levelId: result.levelId, moves: result.moves)
      : null;
}
