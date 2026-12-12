import '../../dtos/command_dtos.dart';
import '../../ports/i_command_handler.dart';
import '../../session/game_journal.dart';

/// Saves the game in progress again with the current clock, for example
/// when the app goes to the background, so Fit keeps the seconds played.
final class CheckpointGameUseCase
    implements ICommandHandler<EmptyCommand, void> {
  const CheckpointGameUseCase(this._journal);

  final GameJournal _journal;

  @override
  Future<void> execute([EmptyCommand command = const EmptyCommand()]) =>
      _journal.checkpoint();
}
