import '../../session/resumable_elapsed_time.dart';

/// Pauses or resumes the game clock, so time spent in the pause menu or with
/// the app in the background does not count toward Fit's time.
final class SetGamePausedUseCase {
  const SetGamePausedUseCase(this._clock);

  final ResumableElapsedTime _clock;

  void execute(bool paused) => paused ? _clock.pause() : _clock.resume();
}
