import '../../session/game_journal.dart';

/// Saves the game in progress again with the current clock, for example
/// when the app goes to the background, so Fit keeps the seconds played.
final class CheckpointGameUseCase {
  const CheckpointGameUseCase(this._journal);

  final GameJournal _journal;

  Future<void> execute() => _journal.checkpoint();
}
