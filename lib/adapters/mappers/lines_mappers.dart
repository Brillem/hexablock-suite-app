import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../../domain/moves/place_piece.dart';
import '../../domain/variants/lines/lines_config.dart';
import '../../domain/variants/lines/lines_context.dart';
import 'hex_keys.dart';
import 'snapshot_mapping.dart';
import 'start_game_mapper.dart';

/// Mappers that connect Hexa Lines to the application.
abstract final class LinesMappers {
  static final start =
      StartGameMapper<LinesOptionsDto, LinesContext, LinesConfig>(
        mapConfig: (options) => LinesConfig(seed: options.seed),
        mapView: (input, context) => StartGameDto(
          mode: input.mode,
          snapshot: GameSnapshotDto(
            board: SnapshotMapping.board(context.board, SnapshotMapping.color),
            score: context.currentScore,
            moves: context.moves,
            visiblePieces: [
              for (final piece in context.tray)
                SnapshotMapping.piece(piece, SnapshotMapping.color),
            ],
            variant: VariantStateDto<Object>(
              details: LinesStateDetailsDto(streak: context.streak),
            ),
          ),
        ),
      );

  static final moves = MoveMapper<PlacePiece>(placePiece);

  /// Lines and Sort share the placement command.
  static Either<GameError, PlacePiece> placePiece(Object details) {
    if (details is! PlacePieceDto) {
      return const Left(GameError('Expected a piece placement'));
    }
    return HexKeys.decode(details.anchor)
        .map((anchor) => PlacePiece(pieceId: details.pieceId, anchor: anchor));
  }
}
