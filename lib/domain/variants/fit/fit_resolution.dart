import '../../game/game_outcome.dart';
import '../../game/turn_step_result.dart';
import '../../rules/i_resolution_model.dart';
import 'fit_context.dart';

/// Fit has nothing to resolve; it wins once the figure is fully covered.
final class FitResolution implements IResolutionModel<int, FitContext> {
  const FitResolution();

  @override
  TurnStepResult<FitContext> checkResolution(FitContext context) =>
      TurnStepResult(context: context, events: const []);

  /// Victory when every cell is covered; Fit has no defeat.
  @override
  GameOutcome checkEndGame(FitContext context) {
    final board = context.board;
    final covered = board.getPositions().every(
      (position) => board.getValue(position) != null,
    );
    return covered ? GameOutcome.victory : GameOutcome.playing;
  }
}
