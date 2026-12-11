import '../../application/ports/i_tutorial_progress_store.dart';
import '../../domain/game/hexa_modes.dart';

/// Keeps seen tutorials in memory for the running app.
final class InMemoryTutorialStore implements ITutorialProgressStore {
  final _seen = <HexaModes>{};

  @override
  Future<bool> wasSeen(HexaModes mode) async => _seen.contains(mode);

  @override
  Future<void> markSeen(HexaModes mode) async => _seen.add(mode);
}
