import '../../domain/game/hexa_modes.dart';
import '../dtos/command_dtos.dart';
import '../ports/i_game_module.dart';

/// Looks up the concrete game module and checks how the mode starts.
final class GameModuleRegistry {
  GameModuleRegistry(Map<HexaModes, IGameModule> byMode)
    : _byMode = Map.unmodifiable(byMode);

  final Map<HexaModes, IGameModule> _byMode;

  IGameModule select(HexaModes mode, GameStartKind kind) {
    final module = _byMode[mode];
    if (module == null) {
      throw StateError('No game module registered for ${mode.name}');
    }
    if (module.kind != kind) {
      throw StateError('${mode.name} starts with ${module.kind.name}');
    }
    return module;
  }
}
