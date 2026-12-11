import 'package:flutter/widgets.dart';

/// Remembers which tutorials the player has already seen, by tutorial id
/// (`lines`, `merge`, `fit-1`, `fit-2`, `sort-1`).
abstract interface class TutorialSeenStore {
  Future<bool> hasSeen(String tutorialId);
  Future<void> markSeen(String tutorialId);
}

/// Keeps the seen tutorials for as long as the app runs.
final class InMemoryTutorialSeenStore implements TutorialSeenStore {
  final Set<String> _seen = {};

  @override
  Future<bool> hasSeen(String tutorialId) async => _seen.contains(tutorialId);

  @override
  Future<void> markSeen(String tutorialId) async => _seen.add(tutorialId);
}

/// Provides the [TutorialSeenStore] to the game screens.
class TutorialScope extends InheritedWidget {
  const TutorialScope({super.key, required this.store, required super.child});

  final TutorialSeenStore store;

  /// The app-wide fallback when no scope is above [context].
  static final TutorialSeenStore _fallback = InMemoryTutorialSeenStore();

  static TutorialSeenStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TutorialScope>()?.store ??
      _fallback;

  @override
  bool updateShouldNotify(TutorialScope oldWidget) => store != oldWidget.store;
}
