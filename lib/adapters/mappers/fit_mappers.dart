import '../../application/dtos/cell_dtos.dart';
import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/level_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../../domain/moves/fit_move.dart';
import '../../domain/moves/move_fit_piece.dart';
import '../../domain/moves/place_fit_piece.dart';
import '../../domain/moves/remove_fit_piece.dart';
import '../../domain/pieces/piece.dart';
import '../../domain/variants/fit/fit_context.dart';
import '../../domain/variants/fit/fit_level.dart';
import 'hex_keys.dart';
import 'level_board_mapping.dart';
import 'snapshot_mapping.dart';
import 'start_game_mapper.dart';

/// Mappers that connect Hexa Fit to the application.
abstract final class FitMappers {
  static final start =
      StartGameMapper<LevelDto<FitLevelDetailsDto>, FitContext, FitLevel>(
        mapConfig: level,
        mapView: (input, context) => StartGameDto(
          mode: input.mode,
          levelId: input.details.levelId,
          snapshot: GameSnapshotDto(
            board: SnapshotMapping.board(context.board, SnapshotMapping.number),
            score: context.currentScore,
            moves: context.moves,
            visiblePieces: [
              for (final piece in context.getAvailablePieces())
                SnapshotMapping.piece(piece, SnapshotMapping.number),
            ],
            variant: VariantStateDto<Object>(
              details: FitStateDetailsDto(elapsedTime: context.elapsedTime),
            ),
          ),
        ),
      );

  static FitLevel level(LevelDto<FitLevelDetailsDto> dto) => FitLevel(
    levelID: dto.levelId,
    boardShape: LevelBoardMapping.shape(dto.initialBoard),
    pieces: [
      for (final piece in dto.details.pieces)
        Piece<int>(
          id: piece.id,
          anchor: HexKeys.parse(piece.anchor),
          value: (piece.value.details as NumericCellDetailsDto).value,
          components: piece.components.map(HexKeys.parse),
        ),
    ],
    maxMoves: dto.details.maxMoves,
    maxTimeSeconds: dto.details.maxTimeSeconds,
  );

  static final moves = MoveMapper<FitMove>(
    (details) => switch (details) {
      PlaceFitPieceDto() => HexKeys.decode(details.anchor).map<FitMove>(
        (anchor) => PlaceFitPiece(
          pieceId: details.pieceId,
          anchor: anchor,
          rotationSteps: details.rotationSteps,
        ),
      ),
      RemoveFitPieceDto() => Right(RemoveFitPiece(pieceId: details.pieceId)),
      MoveFitPieceDto() => HexKeys.decode(details.offset).map<FitMove>(
        (offset) => MoveFitPiece(pieceId: details.pieceId, offset: offset),
      ),
      _ => const Left(GameError('Expected a Fit placement or removal')),
    },
  );
}
