import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../application/ports/i_mappers.dart';
import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../../domain/moves/place_piece.dart';
import '../../domain/variants/lines/lines_config.dart';
import '../../domain/variants/lines/lines_context.dart';
import 'hex_keys.dart';
import 'snapshot_mapping.dart';

final class LinesStartGameMapper
    implements IStartGameMapper<LinesOptionsDto, LinesContext, LinesConfig> {
  const LinesStartGameMapper();

  @override
  LinesConfig toConfig(LinesOptionsDto options) =>
      LinesConfig(seed: options.seed);

  @override
  StartGameDto toView(LinesOptionsDto input, LinesContext context) =>
      StartGameDto(
        mode: input.mode,
        snapshot: GameSnapshotDto(
          board: SnapshotMapping.board(context.board, SnapshotMapping.color),
          score: context.currentScore,
          moves: context.moves,
          visiblePieces: [
            for (final piece in context.tray)
              SnapshotMapping.piece(piece, SnapshotMapping.color),
          ],
          variant: LinesStateDetailsDto(streak: context.streak),
        ),
      );
}

final class PlacePieceMapper implements IMoveMapper<PlacePieceDto, PlacePiece> {
  const PlacePieceMapper();

  @override
  Either<GameError, PlacePiece> toMove(PlacePieceDto details) => HexKeys.decode(
    details.anchor,
  ).map((anchor) => PlacePiece(pieceId: details.pieceId, anchor: anchor));
}
