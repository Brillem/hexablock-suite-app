/// Port that tells Fit how long the current attempt has lasted.
///
/// The domain never reads the clock; the application supplies the time.
abstract interface class IElapsedTime {
  /// Starts counting a new attempt from zero.
  void start();

  int elapsedSeconds();
}

/// A clock that never advances, used when time does not matter.
final class NoElapsedTime implements IElapsedTime {
  const NoElapsedTime();

  @override
  void start() {}

  @override
  int elapsedSeconds() => 0;
}
