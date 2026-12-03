import 'package:hexablock_suite/domain/variants/fit/i_elapsed_time.dart';

/// A clock that always reports the same number of seconds.
final class FixedElapsedTime implements IElapsedTime {
  FixedElapsedTime(this.seconds);

  int seconds;

  @override
  void start() {}

  @override
  int elapsedSeconds() => seconds;
}
