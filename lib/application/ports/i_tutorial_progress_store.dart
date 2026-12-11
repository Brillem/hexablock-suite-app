/// Remembers, on this device, which tutorials the player has seen.
///
/// Tutorials are named by open ids (for example `lines`, `fit-1`), so a mode
/// can have one tutorial or one per level without changing this port.
abstract interface class ITutorialProgressStore {
  Future<bool> hasSeen(String tutorialId);

  /// Records that [tutorialId] was seen. Marking it again is a no-op.
  Future<void> markSeen(String tutorialId);
}
