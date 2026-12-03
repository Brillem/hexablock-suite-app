import 'package:flutter/foundation.dart';

import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../../infrastructure/hexa_suite_composition.dart';

/// Holds the current snapshot of one game and forwards commands to use cases.
class GameController extends ChangeNotifier {
  GameController(this._suite, this._start);

  final HexaSuiteComposition _suite;
  final Future<StartGameDto> Function(HexaSuiteComposition suite) _start;

  GameSnapshotDto? _snapshot;
  Object? _loadError;
  bool _busy = false;

  GameSnapshotDto? get snapshot => _snapshot;
  Object? get loadError => _loadError;
  bool get busy => _busy;

  /// Starts (or restarts) the game.
  Future<void> start() async {
    _snapshot = null;
    _loadError = null;
    notifyListeners();
    try {
      _snapshot = (await _start(_suite)).snapshot;
    } catch (error) {
      _loadError = error;
    }
    notifyListeners();
  }

  /// Applies a move. Returns the error message of a rejected move.
  Future<String?> move(Object details) => _run(
    () => _suite.applyMove.execute(ApplyMoveCommand<Object>(details: details)),
  );

  /// Undoes the last move. Returns the error message of a rejection.
  Future<String?> undo() =>
      _run(() => _suite.undoMove.execute(const UndoMoveCommand()));

  /// Redoes the move undone last. Returns the error message of a rejection.
  Future<String?> redo() =>
      _run(() => _suite.redoMove.execute(const RedoMoveCommand()));

  Future<String?> _run(
    Future<Either<GameError, GameSnapshotDto>> Function() action,
  ) async {
    if (_busy || _snapshot == null) return null;
    _busy = true;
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
