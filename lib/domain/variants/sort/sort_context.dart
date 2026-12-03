import '../../cells/stack.dart';
import '../../core/either.dart';
import '../../core/game_error.dart';
import '../../game/game_outcome.dart';
import '../../game/level_id.dart';
import '../../game/tray_game_context.dart';
import '../../progress/results.dart';

/// Hexa Sort state: board of stacks, tray of three stacks and goal count.
final class SortContext
    extends TrayGameContext<Stack, SortResult, SortContext> {
  SortContext({
    required super.board,
    required super.tray,
    required this.goalsTarget,
    required this.levelID,
    this.goalsDone = 0,
    super.currentScore,
    super.moves,
  });

  /// Stacks completed so far.
  int goalsDone;

  /// Completed stacks needed to win.
  final int goalsTarget;

  final LevelID levelID;

  @override
  SortContext clone() => SortContext(
    board: board.clone(),
    tray: copyTray((stack) => stack.clone()),
    goalsTarget: goalsTarget,
    levelID: levelID,
    goalsDone: goalsDone,
    currentScore: currentScore,
    moves: moves,
  );

  @override
  Either<GameError, SortResult> getEndGameResult(GameOutcome outcome) =>
      outcome == GameOutcome.playing
      ? const Left(GameError('The game has not ended'))
      : Right(SortResult(levelId: levelID, outcome: outcome, moves: moves));
}
