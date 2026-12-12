import '../../ports/i_command_handler.dart';
import '../../ports/i_tutorial_progress_store.dart';

/// Records that the player went through a tutorial.
final class MarkTutorialSeenUseCase implements ICommandHandler<String, void> {
  const MarkTutorialSeenUseCase(this._store);

  final ITutorialProgressStore _store;

  @override
  Future<void> execute(String tutorialId) => _store.markSeen(tutorialId);
}
