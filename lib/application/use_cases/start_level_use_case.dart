import '../dtos/command_dtos.dart';
import '../dtos/snapshot_dtos.dart';
import '../ports/i_command_handler.dart';
import '../ports/i_game_module.dart';
import '../ports/i_level_repository.dart';

/// Loads a designed level (Fit and Sort) and starts it.
final class StartLevelUseCase
    implements ICommandHandler<StartLevelCommand, StartGameDto> {
  StartLevelUseCase(this._repository, this._registry);

  final ILevelRepository _repository;
  final IGameModuleRegistry _registry;

  @override
  Future<StartGameDto> execute(StartLevelCommand command) async {
    final mode = command.levelId.getMode();
    final module = _registry.select(mode, GameStartKind.level);
    final level = await _repository.load(command.levelId);
    return module.start(StartGameInput<Object>(mode: mode, details: level));
  }
}
