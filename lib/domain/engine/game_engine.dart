import '../core/either.dart';
import '../core/game_error.dart';
import '../game/game_context.dart';
import '../game/game_outcome.dart';
import '../game/turn_step_result.dart';
import '../rules/game_rules.dart';
import 'defeat_state.dart';
import 'history.dart';
import 'paused_state.dart';
import 'playing_state.dart';
import 'resolving_state.dart';
import 'state_engine.dart';
import 'victory_state.dart';

/// Generic game loop shared by every variant.
///
/// The engine never asks which variant it runs: the type parameters close the
/// variant and the rules hold its strategies.
final class GameEngine<
  TCellValue,
  TContext extends GameContext<TCellValue, TResult, TContext>,
  TResult,
  TMove
> {
  GameEngine({
    required this._rules,
    required TContext initialContext,
    this._history,
  }) : _currentContext = initialContext {
    _state = _resolutionTransitions[GameOutcome.playing]!;
  }

  final GameRules<TCellValue, TContext, TResult, TMove> _rules;
  final History<TContext>? _history;
  TContext _currentContext;
  late StateEngine<TCellValue, TContext, TResult, TMove> _state;
  GameOutcome _outcome = GameOutcome.playing;

  late final Map<GameOutcome, StateEngine<TCellValue, TContext, TResult, TMove>>
  _resolutionTransitions = {
    GameOutcome.playing: PlayingState<TCellValue, TContext, TResult, TMove>(),
    GameOutcome.victory: VictoryState<TCellValue, TContext, TResult, TMove>(),
    GameOutcome.defeat: DefeatState<TCellValue, TContext, TResult, TMove>(),
  };

  /// A copy of the confirmed context, safe to read.
  TContext get currentContext => _currentContext.clone();

  GameOutcome get outcome => _outcome;

  bool get isPaused => _state is PausedState;

  bool get canUndo => _history?.canUndo() ?? false;

  bool get canRedo => _history?.canRedo() ?? false;

  /// Validates, applies, resolves and scores one move, then evaluates the end.
  /// Returns the confirmed context with the events of the turn.
  Either<GameError, TurnStepResult<TContext>> applyMovement(TMove move) {
    final admitting = _state;
    if (!admitting.canApplyMovement()) {
      return admitting.applyMovement(move, _rules, _currentContext);
    }
    if (!_rules.checkMovement(_currentContext, move)) {
      return const Left(GameError('Invalid move'));
    }

    _state = ResolvingState<TCellValue, TContext, TResult, TMove>();
    final turnContext = _currentContext.clone()..countMove();
    final result = admitting.applyMovement(move, _rules, turnContext);

    return result.fold(
      (error) {
        _state = admitting;
        return Left(error);
      },
      (turn) {
        _history?.save(_currentContext);
        _confirm(turn.context);
        return Right(
          TurnStepResult(context: currentContext, events: turn.events),
        );
      },
    );
  }

  /// Restores the previous confirmed context, re-evaluating the outcome.
  Either<GameError, TContext> undo() {
    if (_state is ResolvingState || _state is PausedState) {
      return const Left(GameError('Undo is not available now'));
    }
    final previous = _history?.undo(_currentContext);
    if (previous == null) {
      return const Left(GameError('There is no move to undo'));
    }
    _confirm(previous);
    return Right(currentContext);
  }

  /// Restores the context undone last, re-evaluating the outcome.
  Either<GameError, TContext> redo() {
    if (_state is ResolvingState || _state is PausedState) {
      return const Left(GameError('Redo is not available now'));
    }
    final next = _history?.redo(_currentContext);
    if (next == null) {
      return const Left(GameError('There is no move to redo'));
    }
    _confirm(next);
    return Right(currentContext);
  }

  TurnStepResult<TContext> checkResolution() =>
      _rules.checkResolution(currentContext);

  /// The final result once the game has ended, or a left value while playing.
  Either<void, TResult> checkEndGame() =>
      getEndGameResult().fold((_) => const Left(null), Right.new);

  Either<GameError, TResult> getEndGameResult() =>
      _state.getEndGameResult(_outcome, currentContext);

  bool pauseGame() {
    if (!_state.pauseGame()) return false;
    _state = PausedState<TCellValue, TContext, TResult, TMove>();
    return true;
  }

  bool resumeGame() {
    if (!_state.resumeGame()) return false;
    _state = _resolutionTransitions[_outcome]!;
    return true;
  }

  void _confirm(TContext context) {
    _currentContext = context;
    _outcome = _rules.checkEndGame(context);
    _state = _resolutionTransitions[_outcome]!;
  }
}
