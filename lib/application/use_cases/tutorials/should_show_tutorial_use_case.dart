import '../../../domain/game/hexa_modes.dart';
import '../../ports/i_tutorial_progress_store.dart';

/// Answers whether a mode is being played for the first time, so its
/// tutorial should open before the game.
final class ShouldShowTutorialUseCase {
  const ShouldShowTutorialUseCase(this._store);

  final ITutorialProgressStore _store;

  Future<bool> execute(HexaModes mode) async => !await _store.wasSeen(mode);
}
