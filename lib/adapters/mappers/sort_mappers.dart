import '../../application/dtos/cell_dtos.dart';
import '../../application/dtos/level_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../application/ports/i_mappers.dart';
import '../../domain/cells/color.dart';
import '../../domain/cells/stack.dart';
import '../../domain/variants/sort/sort_context.dart';
import '../../domain/variants/sort/sort_level.dart';
import 'hex_keys.dart';
import 'level_board_mapping.dart';
import 'snapshot_mapping.dart';

final class SortStartGameMapper
    implements IStartGameMapper<SortLevelDto, SortContext, SortLevel> {
  const SortStartGameMapper();

  @override
  SortLevel toConfig(SortLevelDto dto) => SortLevel(
    levelID: dto.levelId,
    boardShape: LevelBoardMapping.shape(dto.initialBoard),
    initialValues: {
      for (final entry in dto.initialBoard.filledCells.entries)
        HexKeys.parse(entry.key): Stack(
          (entry.value as StackCellDetailsDto).colors.map(Color.byName),
        ),
    },
    goalsTarget: dto.goalsTarget,
    seed: dto.seed,
    colors: dto.colors.map(Color.byName),
  );

  @override
  StartGameDto toView(SortLevelDto input, SortContext context) => StartGameDto(
    mode: input.mode,
    levelId: input.levelId,
    snapshot: GameSnapshotDto(
      board: SnapshotMapping.board(context.board, _stack),
      score: context.currentScore,
      moves: context.moves,
      visiblePieces: [
        for (final piece in context.tray) SnapshotMapping.piece(piece, _stack),
      ],
      variant: SortStateDetailsDto(
        goalsDone: context.goalsDone,
        goalsTarget: context.goalsTarget,
        stackCapacity: Stack.capacity,
      ),
    ),
  );

  static CellValueDto _stack(Stack stack) =>
      StackCellDetailsDto(colors: stack.colors.map((c) => c.name));
}
