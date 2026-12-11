import '../../domain/game/hexa_modes.dart';

/// Remembers, on this device, which mode tutorials the player has seen.
abstract interface class ITutorialProgressStore {
  Future<bool> wasSeen(HexaModes mode);

  /// Records that the tutorial of [mode] was seen. Marking it again is a no-op.
  Future<void> markSeen(HexaModes mode);
}
