import '../board/i_board.dart';
import '../core/either.dart';
import '../core/game_error.dart';
import 'game_outcome.dart';

/// State shared by every variant (Prototype).
///
/// `TContext` is the concrete subclass, so [clone] returns the variant's own
/// type and the engine can store copies without knowing the variant.
abstract class GameContext<
  TCellValue,
  TResult,
  TContext extends GameContext<TCellValue, TResult, TContext>
> {
  GameContext({required this._board, this._currentScore = 0, this._moves = 0});

  final IBoard<TCellValue> _board;
  int _currentScore;
  int _moves;

  IBoard<TCellValue> get board => _board;

  int get currentScore => _currentScore;

  int get moves => _moves;

  /// Returns a deep copy: the board and every mutable cell value.
  TContext clone();

  void addScoreDelta(int delta) {
    _currentScore += delta;
  }

  /// Counts one accepted move. The engine calls it once per turn.
  void countMove() {
    _moves++;
  }

  /// Builds the variant result once the game has ended.
  Either<GameError, TResult> getEndGameResult(GameOutcome outcome);

  /// The result of the run so far, for variants whose runs rarely end.
  ///
  /// Most variants store progress only when the game ends, so they refuse.
  Either<GameError, TResult> getProgressSoFar() =>
      const Left(GameError('Progress is stored when the game ends'));
}
