import '../../../domain/core/either.dart';
import '../../../domain/core/game_error.dart';
import '../../../domain/game/hexa_modes.dart';
import '../../dtos/command_dtos.dart';
import '../../dtos/saved_game_dtos.dart';
import '../../dtos/snapshot_dtos.dart';
import '../../ports/i_command_handler.dart';
import '../../ports/i_saved_game_store.dart';
import '../../session/game_journal.dart';
import '../../session/resumable_elapsed_time.dart';

/// Restores the game left in progress in a mode by starting it again and
/// replaying its journal; the games are deterministic, so the result is the
/// same game, history included.
///
/// A save that no longer replays (for example, after a level changed) is
/// discarded and nothing is resumed.
final class ResumeGameUseCase {
  ResumeGameUseCase({
    required this._store,
    required this._journal,
    required this._clock,
    required this._startRun,
    required this._startLevel,
    required this._applyMove,
    required this._undoMove,
    required this._redoMove,
  });

  final ISavedGameStore _store;
  final GameJournal _journal;
  final ResumableElapsedTime _clock;
  final ICommandHandler<StartRunCommand<Object>, StartGameDto> _startRun;
  final ICommandHandler<StartLevelCommand, StartGameDto> _startLevel;
  final ICommandHandler<
    ApplyMoveCommand<Object>,
    Either<GameError, MoveResultDto>
  >
  _applyMove;
  final ICommandHandler<UndoMoveCommand, Either<GameError, GameSnapshotDto>>
  _undoMove;
  final ICommandHandler<RedoMoveCommand, Either<GameError, GameSnapshotDto>>
  _redoMove;

  Future<ResumedGameDto?> execute(HexaModes mode) async {
    final SavedGameDto? saved;
    try {
      saved = await _store.load(mode);
    } on Object {
      return null;
    }
    if (saved == null) return null;
    try {
      final resumed = await _replay(saved);
      _journal.continueWith(saved);
      return ResumedGameDto(
        game: resumed,
        elapsedSeconds: saved.elapsedSeconds,
      );
    } on Object {
      // The active game is now half-replayed: record nothing of it.
      _journal.stop();
      try {
        await _store.clear(mode);
      } on Object {
        // Nothing more to do: the save stays unreadable and is retried later.
      }
      return null;
    }
  }

  Future<StartGameDto> _replay(SavedGameDto saved) async {
    final started = await switch (saved.start) {
      SavedRunStart(:final options) => _startRun.execute(
        StartRunCommand<Object>(mode: saved.mode, options: options),
      ),
      SavedLevelStart(:final levelId) => _startLevel.execute(
        StartLevelCommand(levelId: levelId),
      ),
    };
    // Starting reset the clock; replayed moves must read the saved time.
    _clock.continueFrom(saved.elapsedSeconds);
    var snapshot = started.snapshot;
    for (final step in saved.steps) {
      final result = switch (step) {
        AppliedMoveStep(:final details) => (await _applyMove.execute(
          ApplyMoveCommand<Object>(details: details),
        )).map((turn) => turn.snapshot),
        UndoneStep() => await _undoMove.execute(const UndoMoveCommand()),
        RedoneStep() => await _redoMove.execute(const RedoMoveCommand()),
      };
      snapshot = result.fold(
        (error) => throw StateError('Saved step no longer applies: $error'),
        (next) => next,
      );
    }
    return StartGameDto(
      mode: started.mode,
      levelId: started.levelId,
      snapshot: snapshot,
    );
  }
}
