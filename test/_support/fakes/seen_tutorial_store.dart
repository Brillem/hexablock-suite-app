import 'package:hexablock_suite/ui/tutorial/tutorial_store.dart';

/// A store where every tutorial was already seen, so screen tests that open
/// a game are not covered by a looping tutorial.
final class SeenTutorialStore implements TutorialSeenStore {
  @override
  Future<bool> hasSeen(String tutorialId) async => true;

  @override
  Future<void> markSeen(String tutorialId) async {}
}
