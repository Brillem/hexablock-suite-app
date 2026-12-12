import '../../ports/i_command_handler.dart';
import '../../session/resumable_elapsed_time.dart';

/// Pauses or resumes the game clock, so time spent in the pause menu or with
/// the app in the background does not count toward Fit's time.
final class SetGamePausedUseCase {
  const SetGamePausedUseCase(this._clock);

  final ResumableElapsedTime _clock;

  void execute(bool paused) => paused ? _clock.pause() : _clock.resume();
}

/// Exposes the synchronous clock update through the command-handler contract.
final class SetGamePausedCommandHandler implements ICommandHandler<bool, void> {
  const SetGamePausedCommandHandler(this._useCase);

  final SetGamePausedUseCase _useCase;

  @override
  Future<void> execute(bool paused) async {
    _useCase.execute(paused);
  }
}
