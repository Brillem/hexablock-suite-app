import '../../application/dtos/saved_game_dtos.dart';
import '../../application/ports/i_saved_game_store.dart';
import '../../domain/game/hexa_modes.dart';

/// Keeps saved games in memory for the running app.
final class InMemorySavedGameStore implements ISavedGameStore {
  final _games = <HexaModes, SavedGameDto>{};

  @override
  Future<void> save(SavedGameDto game) async => _games[game.mode] = game;

  @override
  Future<SavedGameDto?> load(HexaModes mode) async => _games[mode];

  @override
  Future<void> clear(HexaModes mode) async => _games.remove(mode);
}
