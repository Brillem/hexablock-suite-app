import '../core/either.dart';
import '../core/game_error.dart';
import '../events/piece_placed.dart';
import '../game/tray_game_context.dart';
import '../game/turn_step_result.dart';
import '../geometry/coordinate.dart';
import '../moves/place_piece.dart';
import '../pieces/piece.dart';
import 'movement.dart';

/// Places a tray piece on empty cells (Lines and Sort).
final class DragMovement<
  TCellValue,
  TContext extends TrayGameContext<TCellValue, Object?, TContext>
>
    implements Movement<TCellValue, TContext, PlacePiece> {
  const DragMovement();

  @override
  bool isValid(TContext context, PlacePiece move) {
    final piece = context.findTrayPiece(move.pieceId);
    return piece != null && fits(context, piece, move.anchor);
  }

  @override
  Either<GameError, TurnStepResult<TContext>> applyMovement(
    TContext context,
    PlacePiece move,
  ) {
    final piece = context.findTrayPiece(move.pieceId);
    if (piece == null) {
      return const Left(GameError('The piece is not in the tray'));
    }
    if (!fits(context, piece, move.anchor)) {
      return const Left(GameError('The piece does not fit there'));
    }
    final cells = cellsAt(piece, move.anchor);
    for (final cell in cells) {
      context.board.setValue(cell, piece.getValue());
    }
    context.removeTrayPiece(piece.id);
    return Right(
      TurnStepResult(
        context: context,
        events: [PiecePlaced(numberOfCells: cells.length)],
      ),
    );
  }

  /// The board cells a piece covers when its pivot sits on [anchor].
  static List<Coordinate> cellsAt<T>(Piece<T> piece, Coordinate anchor) => [
    for (final component in piece.getComponents())
      anchor.calculatePosition(component),
  ];

  /// Whether every cell of the piece is on the board and empty.
  static bool fits<T>(
    TrayGameContext<T, Object?, dynamic> context,
    Piece<T> piece,
    Coordinate anchor,
  ) {
    final positions = context.board.getPositions().toSet();
    return cellsAt(piece, anchor).every(
      (cell) =>
          positions.contains(cell) && context.board.getValue(cell) == null,
    );
  }
}
