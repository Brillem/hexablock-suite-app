import '../../application/dtos/cell_dtos.dart';
import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/level_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../application/ports/i_mappers.dart';
import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../../domain/moves/move_fit_piece.dart';
import '../../domain/moves/place_fit_piece.dart';
import '../../domain/moves/remove_fit_piece.dart';
import '../../domain/pieces/piece.dart';
import '../../domain/variants/fit/fit_context.dart';
import '../../domain/variants/fit/fit_level.dart';
import 'hex_keys.dart';
import 'level_board_mapping.dart';
import 'snapshot_mapping.dart';

final class FitStartGameMapper
    implements IStartGameMapper<FitLevelDto, FitContext, FitLevel> {
  const FitStartGameMapper();

  @override
  FitLevel toConfig(FitLevelDto dto) => FitLevel(
    levelID: dto.levelId,
    boardShape: LevelBoardMapping.shape(dto.initialBoard),
    pieces: [
      for (final piece in dto.pieces)
        Piece<int>(
          id: piece.id,
          anchor: HexKeys.parse(piece.anchor),
          value: (piece.value as NumericCellDetailsDto).value,
          components: piece.components.map(HexKeys.parse),
        ),
    ],
    maxMoves: dto.maxMoves,
    maxTimeSeconds: dto.maxTimeSeconds,
  );

  @override
  StartGameDto toView(FitLevelDto input, FitContext context) => StartGameDto(
    mode: input.mode,
    levelId: input.levelId,
    snapshot: GameSnapshotDto(
      board: SnapshotMapping.board(context.board, SnapshotMapping.number),
      score: context.currentScore,
      moves: context.moves,
      visiblePieces: [
        for (final piece in context.getAvailablePieces())
          SnapshotMapping.piece(piece, SnapshotMapping.number),
      ],
      variant: FitStateDetailsDto(elapsedTime: context.elapsedTime),
    ),
  );
}

final class PlaceFitPieceMapper
    implements IMoveMapper<PlaceFitPieceDto, PlaceFitPiece> {
  const PlaceFitPieceMapper();

  @override
  Either<GameError, PlaceFitPiece> toMove(PlaceFitPieceDto details) =>
      HexKeys.decode(details.anchor).map(
        (anchor) => PlaceFitPiece(
          pieceId: details.pieceId,
          anchor: anchor,
          rotationSteps: details.rotationSteps,
        ),
      );
}

final class RemoveFitPieceMapper
    implements IMoveMapper<RemoveFitPieceDto, RemoveFitPiece> {
  const RemoveFitPieceMapper();

  @override
  Either<GameError, RemoveFitPiece> toMove(RemoveFitPieceDto details) =>
      Right(RemoveFitPiece(pieceId: details.pieceId));
}

final class MoveFitPieceMapper
    implements IMoveMapper<MoveFitPieceDto, MoveFitPiece> {
  const MoveFitPieceMapper();

  @override
  Either<GameError, MoveFitPiece> toMove(MoveFitPieceDto details) =>
      HexKeys.decode(
        details.offset,
      ).map((offset) => MoveFitPiece(pieceId: details.pieceId, offset: offset));
}
