import '../../core/either.dart';
import '../../core/game_error.dart';
import '../../game/game_context.dart';
import '../../game/game_outcome.dart';
import '../../progress/results.dart';

/// Hexa Merge state: a board of numbered tiles and the value that wins.
///
/// Merge has no tray: new tiles spawn directly on the board.
final class MergeContext extends GameContext<int, ScoreResult, MergeContext> {
  MergeContext({
    required super.board,
    required this._targetValue,
    super.currentScore,
    super.moves,
  });

  final int _targetValue;

  /// The tile value that wins the game.
  int get targetValue => _targetValue;

  @override
  MergeContext clone() => MergeContext(
    board: board.clone(),
    targetValue: _targetValue,
    currentScore: currentScore,
    moves: moves,
  );

  /// The final score counts after a victory and after a defeat.
  @override
  Either<GameError, ScoreResult> getEndGameResult(GameOutcome outcome) =>
      outcome == GameOutcome.playing
      ? const Left(GameError('The game has not ended'))
      : Right(ScoreResult(finalScore: currentScore));
}
