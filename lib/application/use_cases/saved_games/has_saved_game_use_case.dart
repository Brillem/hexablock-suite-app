import '../../../domain/game/hexa_modes.dart';
import '../../ports/i_command_handler.dart';
import '../../ports/i_saved_game_store.dart';

/// Answers whether a mode has a game left in progress to resume.
///
/// Storage that cannot be read counts as no saved game.
final class HasSavedGameUseCase implements ICommandHandler<HexaModes, bool> {
  const HasSavedGameUseCase(this._store);

  final ISavedGameStore _store;

  @override
  Future<bool> execute(HexaModes mode) async {
    try {
      return await _store.load(mode) != null;
    } catch (_) {
      return false;
    }
  }
}
