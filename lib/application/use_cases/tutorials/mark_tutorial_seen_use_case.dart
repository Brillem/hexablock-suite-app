import '../../ports/i_tutorial_progress_store.dart';

/// Records that the player went through a tutorial.
final class MarkTutorialSeenUseCase {
  const MarkTutorialSeenUseCase(this._store);

  final ITutorialProgressStore _store;

  Future<void> execute(String tutorialId) => _store.markSeen(tutorialId);
}
