import '../../cells/color.dart';
import '../../core/either.dart';
import '../../core/game_error.dart';
import '../../game/game_outcome.dart';
import '../../game/tray_game_context.dart';
import '../../progress/results.dart';

/// Hexa Lines state: board, tray of three pieces and the line streak.
final class LinesContext
    extends TrayGameContext<Color, ScoreResult, LinesContext> {
  LinesContext({
    required super.board,
    required super.tray,
    this.streak = 0,
    super.currentScore,
    super.moves,
  });

  /// Consecutive turns that cleared at least one line.
  int streak;

  @override
  LinesContext clone() => LinesContext(
    board: board.clone(),
    tray: copyTray((color) => color),
    streak: streak,
    currentScore: currentScore,
    moves: moves,
  );

  /// Lines is endless: the final score counts even after a defeat.
  @override
  Either<GameError, ScoreResult> getEndGameResult(GameOutcome outcome) =>
      outcome == GameOutcome.playing
      ? const Left(GameError('The game has not ended'))
      : Right(ScoreResult(finalScore: currentScore));
}
