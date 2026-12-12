import '../../cells/color.dart';
import '../../events/line_cleared.dart';
import '../../game/game_outcome.dart';
import '../../game/turn_step_result.dart';
import '../../geometry/coordinate.dart';
import '../../geometry/i_geometry.dart';
import '../../pieces/piece_source.dart';
import '../../rules/drag_movement.dart';
import '../../rules/i_resolution_model.dart';
import 'lines_context.dart';

/// Clears full lines on every axis, keeps the streak and refills the tray.
final class LinesResolution implements IResolutionModel<Color, LinesContext> {
  LinesResolution({required this.geometry, required this.pieceSource});

  final IGeometry geometry;
  final PieceSource<Color> pieceSource;

  @override
  TurnStepResult<LinesContext> checkResolution(LinesContext context) {
    final lines = findFullLines(context);
    for (final line in lines) {
      for (final cell in line) {
        context.board.setValue(cell, null);
      }
    }
    context.streak = lines.isEmpty ? 0 : context.streak + 1;
    if (context.isTrayEmpty()) {
      context.refillTray(pieceSource.getNextPieces());
    }
    return TurnStepResult(
      context: context,
      events: [for (final line in lines) LineCleared(cells: line)],
    );
  }

  /// Defeat when no tray piece fits anywhere; Lines has no victory.
  @override
  GameOutcome checkEndGame(LinesContext context) {
    final positions = context.board.getPositions();
    for (final piece in context.tray) {
      for (final anchor in positions) {
        if (DragMovement.fits(context.board, piece, anchor)) {
          return GameOutcome.playing;
        }
      }
    }
    return GameOutcome.defeat;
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
