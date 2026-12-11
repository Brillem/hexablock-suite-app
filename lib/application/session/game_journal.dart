import '../../domain/game/game_outcome.dart';
import '../../domain/game/hexa_modes.dart';
import '../../domain/variants/fit/i_elapsed_time.dart';
import '../dtos/saved_game_dtos.dart';
import '../ports/i_saved_game_store.dart';

/// Records the game in progress step by step and keeps its save current.
///
/// A game is saved while it is playing and forgotten once it ends, so only
/// unfinished games can be resumed. Saving is best effort: a storage failure
/// never interrupts the game, it only leaves nothing to resume.
final class GameJournal {
  GameJournal(this._store, this._clock);

  final ISavedGameStore _store;
  final IElapsedTime _clock;

  HexaModes? _mode;
  SavedGameStart? _start;
  final _steps = <SavedGameStep>[];
  bool _finished = false;

  /// Starts recording a new game, replacing the saved game of [mode].
  Future<void> begin(HexaModes mode, SavedGameStart start) async {
    _mode = mode;
    _start = start;
    _finished = false;
    _steps.clear();
    await _bestEffort(() => _store.clear(mode));
  }

  /// Continues recording a game restored from [saved].
  void continueWith(SavedGameDto saved) {
    _mode = saved.mode;
    _start = saved.start;
    _finished = false;
    _steps
      ..clear()
      ..addAll(saved.steps);
  }

  /// Stops recording without touching any save, for a game in progress that
  /// must not be saved, such as one left half-replayed by a failed resume.
  void stop() {
    _mode = null;
    _start = null;
    _finished = false;
    _steps.clear();
  }

  /// Adds an accepted [step] and saves or forgets the game by its [outcome].
  Future<void> record(SavedGameStep step, GameOutcome outcome) async {
    final mode = _mode;
    if (mode == null) return;
    _steps.add(step);
    // An undo can bring a finished game back to playing.
    _finished = outcome != GameOutcome.playing;
    if (!_finished) {
      await checkpoint();
    } else {
      await _bestEffort(() => _store.clear(mode));
    }
  }

  /// Saves the game in progress again, with the clock as it reads now.
  /// A finished game stays forgotten.
  Future<void> checkpoint() async {
    final mode = _mode;
    final start = _start;
    if (mode == null || start == null || _steps.isEmpty || _finished) return;
    final game = SavedGameDto(
      mode: mode,
      start: start,
      steps: List.unmodifiable(_steps),
      elapsedSeconds: _clock.elapsedSeconds(),
    );
    await _bestEffort(() => _store.save(game));
  }

  static Future<void> _bestEffort(Future<void> Function() write) async {
    try {
      await write();
    } on Object {
      // The game goes on; this save is lost and the previous one may remain.
    }
  }
}
