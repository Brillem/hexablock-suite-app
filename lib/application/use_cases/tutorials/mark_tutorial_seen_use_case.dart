import '../../../domain/game/hexa_modes.dart';
import '../../ports/i_tutorial_progress_store.dart';

/// Records that the player went through the tutorial of a mode.
final class MarkTutorialSeenUseCase {
  const MarkTutorialSeenUseCase(this._store);

  final ITutorialProgressStore _store;

  Future<void> execute(HexaModes mode) => _store.markSeen(mode);
}
