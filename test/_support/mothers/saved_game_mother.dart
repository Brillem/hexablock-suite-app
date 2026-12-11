import 'package:hexablock_suite/application/dtos/command_dtos.dart';
import 'package:hexablock_suite/application/dtos/saved_game_dtos.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';
import 'package:hexablock_suite/domain/game/level_id.dart';

/// Object Mother providing saved games that cover every start and step kind.
final class SavedGameMother {
  const SavedGameMother._();

  static SavedGameDto lines({int moves = 1}) => SavedGameDto(
    mode: HexaModes.hexaLine,
    start: const SavedRunStart(options: LinesOptionsDto(seed: 42)),
    steps: [
      for (var i = 0; i < moves; i++)
        AppliedMoveStep(
          details: PlacePieceDto(pieceId: i + 1, anchor: '0,0'),
        ),
    ],
    elapsedSeconds: 0,
  );

  static SavedGameDto merge() => const SavedGameDto(
    mode: HexaModes.hexaMerge,
    start: SavedRunStart(options: MergeOptionsDto(seed: 11, targetValue: 2048)),
    steps: [
      AppliedMoveStep(
        details: SlideTileDto(origin: '0,0', direction: '1,0'),
      ),
      UndoneStep(),
      RedoneStep(),
    ],
    elapsedSeconds: 0,
  );

  static SavedGameDto fit() => const SavedGameDto(
    mode: HexaModes.hexaFit,
    start: SavedLevelStart(levelId: LevelID(HexaModes.hexaFit, 2)),
    steps: [
      AppliedMoveStep(
        details: PlaceFitPieceDto(pieceId: 1, anchor: '0,0', rotationSteps: 2),
      ),
      AppliedMoveStep(details: MoveFitPieceDto(pieceId: 1, offset: '1,0')),
      AppliedMoveStep(details: RemoveFitPieceDto(pieceId: 1)),
    ],
    elapsedSeconds: 37,
  );

  static SavedGameDto sort() => const SavedGameDto(
    mode: HexaModes.hexaSort,
    start: SavedLevelStart(levelId: LevelID(HexaModes.hexaSort, 1)),
    steps: [
      AppliedMoveStep(details: PlacePieceDto(pieceId: 1, anchor: '-2,2')),
    ],
    elapsedSeconds: 0,
  );
}
