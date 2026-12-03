import '../../domain/game/hexa_modes.dart';
import '../dtos/command_dtos.dart';
import '../dtos/snapshot_dtos.dart';

/// Starts a game of one mode from untyped input.
abstract interface class IGameModule {
  StartGameDto start(StartGameInput<Object> input);
}

/// Selects the module registered for a mode and start kind.
abstract interface class IGameModuleRegistry {
  IGameModule select(HexaModes mode, GameStartKind kind);
}
