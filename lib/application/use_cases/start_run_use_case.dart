import '../dtos/command_dtos.dart';
import '../dtos/snapshot_dtos.dart';
import '../ports/i_command_handler.dart';
import '../ports/i_game_module.dart';

/// Starts free play (Lines and Merge) with the options the player chose.
final class StartRunUseCase
    implements ICommandHandler<StartRunCommand<Object>, StartGameDto> {
  StartRunUseCase(this._registry);

  final IGameModuleRegistry _registry;

  @override
  Future<StartGameDto> execute(StartRunCommand<Object> command) async {
    final module = _registry.select(command.mode, GameStartKind.run);
    return module.start(
      StartGameInput<Object>(mode: command.mode, details: command.options),
    );
  }
}
