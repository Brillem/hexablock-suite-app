import '../dtos/command_dtos.dart';
import '../dtos/snapshot_dtos.dart';
import '../ports/i_command_handler.dart';
import '../session/game_module_registry.dart';

/// Starts free play (Lines and Merge) with the options the player chose.
final class StartRunUseCase
    implements ICommandHandler<StartRunCommand, StartGameDto> {
  StartRunUseCase(this._registry);

  final GameModuleRegistry _registry;

  @override
  Future<StartGameDto> execute(StartRunCommand command) async {
    final module = _registry.select(command.mode, GameStartKind.run);
    return module.start(command);
  }
}
