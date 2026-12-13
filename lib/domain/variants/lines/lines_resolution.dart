import '../../cells/color.dart';
import '../../events/line_cleared.dart';
import '../../game/game_outcome.dart';
import '../../game/turn_step_result.dart';
import '../../geometry/coordinate.dart';
import '../../geometry/i_geometry.dart';
import '../../pieces/piece.dart';
import '../../pieces/piece_source.dart';
import '../../rules/drag_movement.dart';
import '../../rules/i_resolution_model.dart';
import 'lines_context.dart';

/// Clears full lines on every axis, keeps the streak and refills the tray with
/// pieces that can all be placed, so no tray is lost before it is played.
final class LinesResolution implements IResolutionModel<Color, LinesContext> {
  LinesResolution({required this.geometry, required this.pieceSource});

  /// Batches drawn at most per refill while looking for a playable one.
  ///
  /// Three single-cell pieces can always be placed, because filling the last
  /// empty cell completes and clears its lines; the bound only stops a source
  /// that deals no playable batch.
  static const maxRefillDraws = 100;

  final IGeometry geometry;
  final PieceSource<Color> pieceSource;

  @override
  TurnStepResult<LinesContext> checkResolution(LinesContext context) {
    final lines = _clearFullLines(context);
    context.streak = lines.isEmpty ? 0 : context.streak + 1;
    if (context.isTrayEmpty()) {
      context.refillTray(_playableBatch(context));
    }
    return TurnStepResult(
      context: context,
      events: [for (final line in lines) LineCleared(cells: line)],
    );
  }

  /// Defeat when no tray piece fits anywhere; Lines has no victory.
  @override
  GameOutcome checkEndGame(LinesContext context) {
    return _anyFits(context, context.tray)
        ? GameOutcome.playing
        : GameOutcome.defeat;
  }

  /// Draws batches from the seeded source until every piece of one can be
  /// placed in some order, keeping the batch that places the most pieces if
  /// none can.
  ///
  /// The redraws come from the same seeded sequence, so replaying the moves
  /// of a saved game deals the same trays.
  List<Piece<Color>> _playableBatch(LinesContext context) {
    var best = pieceSource.getNextPieces();
    var bestCount = placeableCount(context, best);
    for (
      var draws = 1;
      draws < maxRefillDraws && best.isNotEmpty && bestCount < best.length;
      draws++
    ) {
      final batch = pieceSource.getNextPieces();
      final count = placeableCount(context, batch);
      if (count > bestCount) {
        best = batch;
        bestCount = count;
      }
    }
    return best;
  }

  /// Most [pieces] that can be placed one after another on [context]'s board,
  /// in any order, clearing full lines after each placement.
  int placeableCount(LinesContext context, List<Piece<Color>> pieces) {
    var best = 0;
    final positions = context.board.getPositions();
    for (var i = 0; i < pieces.length; i++) {
      final piece = pieces[i];
      final rest = [...pieces.take(i), ...pieces.skip(i + 1)];
      for (final anchor in positions) {
        if (!DragMovement.fits(context, piece, anchor)) continue;
        final next = context.clone();
        for (final cell in DragMovement.cellsAt(piece, anchor)) {
          next.board.setValue(cell, piece.getValue());
        }
        _clearFullLines(next);
        final count = 1 + placeableCount(next, rest);
        if (count == pieces.length) return count;
        if (count > best) best = count;
      }
    }
    return best;
  }

  bool _anyFits(LinesContext context, Iterable<Piece<Color>> pieces) {
    final positions = context.board.getPositions();
    for (final piece in pieces) {
      for (final anchor in positions) {
        if (DragMovement.fits(context, piece, anchor)) return true;
      }
    }
    return false;
  }

  List<List<Coordinate>> _clearFullLines(LinesContext context) {
    final lines = findFullLines(context);
    for (final line in lines) {
      for (final cell in line) {
        context.board.setValue(cell, null);
      }
    }
    return lines;
  }

  /// Every maximal run of board cells along an axis whose cells are filled.
  List<List<Coordinate>> findFullLines(LinesContext context) {
    final board = context.board;
    final positions = board.getPositions().toSet();
    final half = geometry.getRotationSteps() ~/ 2;
    final lines = <List<Coordinate>>[];
    for (final axis in geometry.getAxes()) {
      final backwards = geometry.rotate(axis, half);
      for (final start in positions) {
        if (positions.contains(start.calculatePosition(backwards))) continue;
        final iterator = board.getLinealIterator(axis, geometry)
          ..setActualCoord(start);
        final line = <Coordinate>[];
        while (iterator.hasNext()) {
          line.add(iterator.getNext());
        }
        if (line.length > 1 && line.every((c) => board.getValue(c) != null)) {
          lines.add(line);
        }
      }
    }
    return lines;
  }
}
