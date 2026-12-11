import '../../domain/variants/fit/i_elapsed_time.dart';

/// Wraps the attempt clock so a resumed game continues from saved seconds
/// and paused time is not counted.
final class ResumableElapsedTime implements IElapsedTime {
  ResumableElapsedTime(this._clock);

  final IElapsedTime _clock;
  int _offsetSeconds = 0;
  int? _pausedAt;

  @override
  void start() {
    _offsetSeconds = 0;
    _pausedAt = null;
    _clock.start();
  }

  /// Restarts the clock so it reads [seconds] now and keeps counting.
  void continueFrom(int seconds) {
    _pausedAt = null;
    _clock.start();
    _offsetSeconds = seconds - _clock.elapsedSeconds();
  }

  /// Stops counting until [resume]; the clock keeps reading the paused value.
  void pause() => _pausedAt ??= elapsedSeconds();

  /// Counts again from the value reached when the clock was paused.
  void resume() {
    final pausedAt = _pausedAt;
    if (pausedAt == null) return;
    _pausedAt = null;
    _offsetSeconds = pausedAt - _clock.elapsedSeconds();
  }

  @override
  int elapsedSeconds() => _pausedAt ?? _offsetSeconds + _clock.elapsedSeconds();
}
