import '../../domain/game/hexa_modes.dart';
import '../dtos/saved_game_dtos.dart';

/// Keeps, on this device, the game left in progress in each mode.
abstract interface class ISavedGameStore {
  /// Stores [game], replacing the saved game of its mode.
  Future<void> save(SavedGameDto game);

  Future<SavedGameDto?> load(HexaModes mode);

  Future<void> clear(HexaModes mode);
}
