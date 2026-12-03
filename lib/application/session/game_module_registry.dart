import '../../domain/game/hexa_modes.dart';
import '../dtos/command_dtos.dart';
import '../dtos/snapshot_dtos.dart';
import '../ports/i_game_module.dart';

/// Registry entry that narrows untyped input to the module's details type.
final class RegisteredGameModule<TDetails> implements IGameModule {
  RegisteredGameModule(this._startTyped);

  final StartGameDto Function(StartGameInput<TDetails> input) _startTyped;

  @override
  StartGameDto start(StartGameInput<Object> input) =>
      _startTyped(_narrow(input));

  StartGameInput<TDetails> _narrow(StartGameInput<Object> input) {
    final details = input.details;
    if (details is! TDetails) {
      throw ArgumentError.value(
        details.runtimeType,
        'details',
        'Expected $TDetails for ${input.mode.name}',
      );
    }
    return StartGameInput<TDetails>(
      mode: input.mode,
      details: details as TDetails,
    );
  }
}

/// Finds the module of a mode without branching on the variant.
final class GameModuleRegistry implements IGameModuleRegistry {
  GameModuleRegistry(Map<HexaModes, (GameStartKind, IGameModule)> byMode)
    : _byMode = Map.unmodifiable(byMode);

  final Map<HexaModes, (GameStartKind, IGameModule)> _byMode;

  @override
  IGameModule select(HexaModes mode, GameStartKind kind) {
    final entry = _byMode[mode];
    if (entry == null) {
      throw StateError('No game module registered for ${mode.name}');
    }
    final (registeredKind, module) = entry;
    if (registeredKind != kind) {
      throw StateError('${mode.name} starts with ${registeredKind.name}');
    }
    return module;
  }
}
