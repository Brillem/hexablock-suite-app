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
final class ResumeGameUseCase
    implements ICommandHandler<HexaModes, ResumedGameDto?> {
  ResumeGameUseCase({
    required this._store,
    required this._journal,
    required this._clock,
    required this._startRun,
    required this._startLevel,
    required this.replayStep,
  });

  final ISavedGameStore _store;
  final GameJournal _journal;
  final ResumableElapsedTime _clock;
  final ICommandHandler<StartRunCommand, StartGameDto> _startRun;
  final ICommandHandler<StartLevelCommand, StartGameDto> _startLevel;
  final Future<Either<GameError, GameSnapshotDto>> Function(
    HexaModes,
    GameSnapshotDto,
    SavedGameStep,
  )
  replayStep;

  @override
  Future<ResumedGameDto?> execute(HexaModes mode) async {
    final SavedGameDto? saved;
    try {
      saved = await _store.load(mode);
    } catch (_) {
      return null;
    }
    if (saved == null) return null;
    try {
      if (saved.mode != mode) throw StateError("Wrong saved mode");
      final resumed = await _replay(saved);
      _journal.continueWith(saved);
      return resumed;
    } catch (_) {
      // The active game is now half-replayed: record nothing of it.
      _journal.stop();
      try {
        await _store.clear(mode);
      } catch (_) {
        // Nothing more to do: the save stays unreadable and is retried later.
      }
      return null;
    }
  }

  Future<ResumedGameDto> _replay(SavedGameDto saved) async {
    if (switch (saved.start) {
      SavedRunStart(:final options) => options.mode != saved.mode,
      SavedLevelStart(:final levelId) => levelId.mode != saved.mode,
    }) {
      throw StateError("Saved start has inconsistent mode");
    }
    final started = await switch (saved.start) {
      SavedRunStart(:final options) => _startRun.execute(options),
      SavedLevelStart(:final levelId) => _startLevel.execute(
        StartLevelCommand(levelId: levelId),
      ),
    };
    // Starting reset the clock; replayed moves must read the saved time.
    _clock.continueFrom(saved.elapsedSeconds);
    var snapshot = started.snapshot;
    for (final step in saved.steps) {
      final result = await replayStep(saved.mode, started.snapshot, step);
      snapshot = result.fold(
        (error) => throw StateError('Saved step no longer applies: $error'),
        (next) => next,
      );
    }
    return ResumedGameDto(
      initialSnapshot: started.snapshot,
      elapsedSeconds: saved.elapsedSeconds,
      game: StartGameDto(
        mode: started.mode,
        levelId: started.levelId,
        snapshot: snapshot,
      ),
    );
  }
}
