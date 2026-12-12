import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import '../../domain/progress/progress_entry.dart';
import '../dtos/level_dtos.dart';
import '../ports/i_command_handler.dart';
import '../ports/i_level_repository.dart';
import '../ports/i_progress_repository.dart';
import 'save_progress_use_case.dart';

/// Lists the levels of a mode with the player's progress.
///
/// The first level is always open; every other level opens once the player
/// has completed the level before it.
final class ListLevelsUseCase
    implements ICommandHandler<HexaModes, List<LevelEntryDto>> {
  ListLevelsUseCase(this._levels, this._progress);

  final ILevelCatalog _levels;
  final IProgressRepository _progress;

  @override
  Future<List<LevelEntryDto>> execute(
    HexaModes mode, {
    String playerId = SaveProgressUseCase.localPlayerId,
  }) async {
    final ids = await _levels.listLevels(mode);
    final progress = await _progress.load(playerId, mode);
    final completed = <LevelID>{};
    final stars = <LevelID, int>{};
    for (final entry in progress.entries) {
      switch (entry) {
        case LevelCompleted(:final levelId):
          completed.add(levelId);
        case LevelRated(:final levelId, stars: final rating):
          completed.add(levelId);
          final best = stars[levelId];
          if (best == null || rating > best) stars[levelId] = rating;
        case ScoreEntry():
          break;
      }
    }
    return [
      for (var index = 0; index < ids.length; index++)
        LevelEntryDto(
          levelId: ids[index],
          locked: index > 0 && !completed.contains(ids[index - 1]),
          completed: completed.contains(ids[index]),
          stars: stars[ids[index]],
        ),
    ];
  }
}
