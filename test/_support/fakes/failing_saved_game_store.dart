import 'package:hexablock_suite/application/dtos/saved_game_dtos.dart';
import 'package:hexablock_suite/application/ports/i_saved_game_store.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

/// A device whose saved-game storage fails on every call.
final class FailingSavedGameStore implements ISavedGameStore {
  @override
  Future<void> save(SavedGameDto game) async =>
      throw StateError('Storage unavailable');

  @override
  Future<SavedGameDto?> load(HexaModes mode) async =>
      throw StateError('Storage unavailable');

  @override
  Future<void> clear(HexaModes mode) async =>
      throw StateError('Storage unavailable');
}
