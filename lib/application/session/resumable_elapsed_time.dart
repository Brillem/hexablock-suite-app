import '../../domain/variants/fit/i_elapsed_time.dart';

/// Wraps the attempt clock so a resumed game continues from saved seconds.
final class ResumableElapsedTime implements IElapsedTime {
  ResumableElapsedTime(this._clock);

  final IElapsedTime _clock;
  int _offsetSeconds = 0;

  @override
  void start() {
    _offsetSeconds = 0;
    _clock.start();
  }

  /// Restarts the clock so it reads [seconds] now and keeps counting.
  void continueFrom(int seconds) {
    _clock.start();
    _offsetSeconds = seconds - _clock.elapsedSeconds();
  }

  @override
  int elapsedSeconds() => _offsetSeconds + _clock.elapsedSeconds();
}
