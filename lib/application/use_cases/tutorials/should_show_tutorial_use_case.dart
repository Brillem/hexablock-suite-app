import '../../ports/i_command_handler.dart';
import '../../ports/i_tutorial_progress_store.dart';

/// Answers whether a tutorial has never been seen, so it should open before
/// the game.
final class ShouldShowTutorialUseCase implements ICommandHandler<String, bool> {
  const ShouldShowTutorialUseCase(this._store);

  final ITutorialProgressStore _store;

  @override
  Future<bool> execute(String tutorialId) async =>
      !await _store.hasSeen(tutorialId);
}
