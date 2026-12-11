import '../../infrastructure/hexa_suite_composition.dart';
import 'tutorial_store.dart';

/// Keeps the seen tutorials through the suite's use cases, so they survive
/// app restarts wherever the composition stores them.
final class SuiteTutorialStore implements TutorialSeenStore {
  const SuiteTutorialStore(this._suite);

  final HexaSuiteComposition _suite;

  @override
  Future<bool> hasSeen(String tutorialId) async =>
      !await _suite.shouldShowTutorial.execute(tutorialId);

  @override
  Future<void> markSeen(String tutorialId) =>
      _suite.markTutorialSeen.execute(tutorialId);
}
