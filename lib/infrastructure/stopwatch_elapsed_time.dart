import '../domain/variants/fit/i_elapsed_time.dart';

/// Measures a Fit attempt with the device clock.
final class StopwatchElapsedTime implements IElapsedTime {
  final _stopwatch = Stopwatch();

  @override
  void start() {
    _stopwatch
      ..reset()
      ..start();
  }

  @override
  int elapsedSeconds() => _stopwatch.elapsed.inSeconds;
}
