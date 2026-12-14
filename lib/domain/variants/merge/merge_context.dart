import '../../core/either.dart';
import '../../core/game_error.dart';
import '../../game/game_context.dart';
import '../../game/game_outcome.dart';
import '../../progress/results.dart';

/// Hexa Merge state: a board of numbered tiles, the goal tile and whether
/// the run has reached it.
///
/// Merge has no tray: new tiles spawn directly on the board. Reaching the
/// goal does not end the run: play goes on until no slide is left.
final class MergeContext extends GameContext<int, ScoreResult, MergeContext> {
  MergeContext({
    required super.board,
    required this._targetValue,
    super.currentScore,
    super.moves,
    this._goalReached = false,
  });

  final int _targetValue;
  bool _goalReached;

  /// Whether a tile has reached [targetValue] in this run.
  bool get goalReached => _goalReached;

  /// The highest tile on the board, or 0 when the board is empty.
  int get bestTile {
    var best = 0;
    for (final position in board.getPositions()) {
      final value = board.getValue(position);
      if (value != null && value > best) best = value;
    }
    return best;
  }

  /// Records that the goal was reached; it stays reached for the run.
  void markGoalReached() {
    _goalReached = true;
  }

  /// The goal tile value.
  int get targetValue => _targetValue;

  @override
  MergeContext clone() => MergeContext(
    board: board.clone(),
    targetValue: _targetValue,
    currentScore: currentScore,
    moves: moves,
    goalReached: _goalReached,
  );

  /// The final score and best tile count after a victory and a defeat.
  @override
  Either<GameError, ScoreResult> getEndGameResult(GameOutcome outcome) =>
      outcome == GameOutcome.playing
      ? const Left(GameError('The game has not ended'))
      : Right(ScoreResult(finalScore: currentScore, bestTile: bestTile));

  /// A Merge run goes on past the goal and rarely ends, so its score and
  /// best tile so far are stored when the player leaves it.
  @override
  Either<GameError, ScoreResult> getProgressSoFar() =>
      Right(ScoreResult(finalScore: currentScore, bestTile: bestTile));
}
