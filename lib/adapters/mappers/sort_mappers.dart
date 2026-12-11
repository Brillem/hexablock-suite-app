import '../../application/dtos/cell_dtos.dart';
import '../../application/dtos/level_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/cells/color.dart';
import '../../domain/cells/stack.dart';
import '../../domain/moves/place_piece.dart';
import '../../domain/variants/sort/sort_context.dart';
import '../../domain/variants/sort/sort_level.dart';
import 'hex_keys.dart';
import 'level_board_mapping.dart';
import 'lines_mappers.dart';
import 'snapshot_mapping.dart';
import 'start_game_mapper.dart';

/// Mappers that connect Hexa Sort to the application.
abstract final class SortMappers {
  static final start =
      StartGameMapper<LevelDto<SortLevelDetailsDto>, SortContext, SortLevel>(
        mapConfig: level,
        mapView: (input, context) => StartGameDto(
          mode: input.mode,
          levelId: input.details.levelId,
          snapshot: GameSnapshotDto(
            board: SnapshotMapping.board(context.board, stack),
            score: context.currentScore,
            moves: context.moves,
            visiblePieces: [
              for (final piece in context.tray)
                SnapshotMapping.piece(piece, stack),
            ],
            variant: VariantStateDto<Object>(
              details: SortStateDetailsDto(
                goalsDone: context.goalsDone,
                goalsTarget: context.goalsTarget,
                stackCapacity: Stack.capacity,
              ),
            ),
          ),
        ),
      );

  static SortLevel level(LevelDto<SortLevelDetailsDto> dto) => SortLevel(
    levelID: dto.levelId,
    boardShape: LevelBoardMapping.shape(dto.initialBoard),
    initialValues: {
      for (final entry in dto.initialBoard.filledCells.entries)
        HexKeys.parse(entry.key): Stack(
          (entry.value.details as StackCellDetailsDto).colors.map(Color.byName),
        ),
    },
    goalsTarget: dto.details.goalsTarget,
    seed: dto.details.seed,
    colors: dto.details.colors.map(Color.byName),
  );

  static CellValueDto<Object> stack(Stack stack) => CellValueDto<Object>(
    kind: CellValueKind.stack,
    details: StackCellDetailsDto(colors: stack.colors.map((c) => c.name)),
  );

  /// Sort places stacks with the same command as Lines.
  static final moves = MoveMapper<PlacePiece>(LinesMappers.placePiece);
}
