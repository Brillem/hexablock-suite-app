import '../../domain/game/level_id.dart';
import '../dtos/level_dtos.dart';
import '../ports/i_level_repository.dart';

/// Reads a level's definition without starting it, so showing a level
/// leaves the game in progress and its save untouched.
final class DescribeLevelUseCase {
  const DescribeLevelUseCase(this._levels);

  final ILevelRepository _levels;

  Future<LevelDto<Object>> execute(LevelID levelId) => _levels.load(levelId);
}
