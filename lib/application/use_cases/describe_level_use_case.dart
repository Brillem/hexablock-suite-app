import '../../domain/game/level_id.dart';
import '../dtos/level_dtos.dart';
import '../ports/i_command_handler.dart';
import '../ports/i_level_repository.dart';

/// Reads a level's definition without starting it, so showing a level
/// leaves the game in progress and its save untouched.
final class DescribeLevelUseCase implements ICommandHandler<LevelID, LevelDto> {
  const DescribeLevelUseCase(this._levels);

  final ILevelRepository _levels;

  @override
  Future<LevelDto> execute(LevelID levelId) => _levels.load(levelId);
}
