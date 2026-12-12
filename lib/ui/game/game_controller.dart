import 'package:flutter/foundation.dart';

import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/event_dtos.dart';
import '../../application/dtos/saved_game_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../../application/ports/i_game_actions.dart';
import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import '../../infrastructure/hexa_suite_composition.dart';

/// Holds the current snapshot of one game and forwards commands to use cases.
///
/// With [resumes], the first start continues the game left in progress in
/// that mode (for a level mode, only when it is the same [level]); restarts
/// always begin a new game.
class GameController<TActions> extends ChangeNotifier {
  GameController(
    this._suite,
    this._start, {
    required BoundGameActions<TActions>? Function() actions,
    this.resumes,
    this.level,
  }) : _currentActions = actions;
  final BoundGameActions<TActions>? Function() _currentActions;
  BoundGameActions<TActions>? _actions;
  TActions get moves => _actions!.moves;
  final HexaSuiteComposition _suite;
  final Future<StartGameDto> Function(HexaSuiteComposition suite) _start;

  /// The mode whose saved game the first start continues, if any.
  final HexaModes? resumes;

  /// The level this screen plays, for a level mode.
  final LevelID? level;

  int? _resumedSeconds;

  /// The seconds the attempt clock showed when the resumed game was saved;
  /// null when the current game did not come from a save.
  int? get resumedSeconds => _resumedSeconds;

  GameSnapshotDto? _snapshot;
  List<GameEventDto> _lastEvents = const [];
  Object? _loadError;
  bool _busy = false;

  GameSnapshotDto? get snapshot => _snapshot;

  /// What happened in the last command; empty unless it was an accepted move.
  List<GameEventDto> get lastEvents => _lastEvents;
  Object? get loadError => _loadError;
  bool get busy => _busy;

  /// Starts the game, continuing a saved one unless [fresh].
  Future<void> start({bool fresh = false}) async {
    _actions = null;
    _snapshot = null;
    _lastEvents = const [];
    _loadError = null;
    _resumedSeconds = null;
    notifyListeners();
    try {
      final resumed = fresh ? null : await _resume();
      _resumedSeconds = resumed?.elapsedSeconds;
      final game = resumed?.game ?? await _start(_suite);
      final actions = _currentActions();
      if (actions == null ||
          !identical(
            actions.initialSnapshot,
            resumed?.initialSnapshot ?? game.snapshot,
          )) {
        throw StateError(
          'The game was replaced before its controls were attached',
        );
      }
      _actions = actions;
      _snapshot = game.snapshot;
    } catch (error) {
      _loadError = error;
    }
    notifyListeners();
  }

  /// The saved game of [resumes], when it belongs to this screen.
  Future<ResumedGameDto?> _resume() async {
    final mode = resumes;
    if (mode == null) return null;
    final resumed = await _suite.resumeGame.execute(mode);
    if (resumed == null || resumed.game.levelId != level) return null;
    return resumed;
  }

  /// Applies a move. Returns the error message of a rejected move.
  Future<String?> move<T>(MoveHandler<T> handler, T details) => _run(() async {
    final result = await handler.execute(ApplyMoveCommand<T>(details: details));
    return result.map((turn) {
      _lastEvents = turn.events;
      return turn.snapshot;
    });
  });

  /// Saves the game in progress with the clock as it reads now, so a
  /// resumed Fit level keeps its seconds.
  Future<void> checkpoint() => _suite.checkpointGame.execute();

  /// Stops or restarts the game clock, so paused time is not counted.
  void setPaused(bool paused) => _suite.setGamePaused.execute(paused);

  /// Undoes the last move. Returns the error message of a rejection.
  Future<String?> undo() =>
      _run(() => _actions!.undo.execute(const UndoMoveCommand()));

  /// Redoes the move undone last. Returns the error message of a rejection.
  Future<String?> redo() =>
      _run(() => _actions!.redo.execute(const RedoMoveCommand()));

  Future<String?> _run(
    Future<Either<GameError, GameSnapshotDto>> Function() action,
  ) async {
    if (_busy || _snapshot == null) return null;
    _busy = true;
    _lastEvents = const [];
    try {
      final result = await action();
      return result.fold<String?>((error) => error.message, (next) {
        _snapshot = next;
        return null;
      });
    } catch (error) {
      return '$error';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
