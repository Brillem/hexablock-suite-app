import '../../application/ports/i_tutorial_progress_store.dart';

/// Keeps seen tutorials in memory for the running app.
final class InMemoryTutorialStore implements ITutorialProgressStore {
  final _seen = <String>{};

  @override
  Future<bool> hasSeen(String tutorialId) async => _seen.contains(tutorialId);

  @override
  Future<void> markSeen(String tutorialId) async => _seen.add(tutorialId);
}
