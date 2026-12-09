import '../../board/i_board.dart';
import '../../core/either.dart';
import '../../core/game_error.dart';
import '../../events/tile_slid.dart';
import '../../events/tiles_merged.dart';
import '../../game/turn_step_result.dart';
import '../../geometry/coordinate.dart';
import '../../geometry/i_geometry.dart';
import '../../moves/slide_tile.dart';
import '../../rules/movement.dart';
import 'merge_context.dart';

/// Slides one tile in a direction until the board edge or another tile.
///
/// Colliding with a tile of equal value merges both: the destination doubles
/// and the origin is cleared. A slide that changes nothing is invalid.
final class MergeSlideMovement
    implements Movement<int, MergeContext, SlideTile> {
  const MergeSlideMovement(this.geometry);

  final IGeometry geometry;

  @override
  bool isValid(MergeContext context, SlideTile move) =>
      _plan(context.board, move) != null;

  @override
  Either<GameError, TurnStepResult<MergeContext>> applyMovement(
    MergeContext context,
    SlideTile move,
  ) {
    final plan = _plan(context.board, move);
    if (plan == null) return const Left(GameError('Invalid move'));
    final board = context.board;
    final value = board.getValue(move.origin)!;
    board.setValue(move.origin, null);
    board.setValue(plan.destination, plan.value);
    return Right(
      TurnStepResult(
        context: context,
        events: [
          TileSlid(from: move.origin, to: plan.destination, value: value),
          if (plan.merged) TilesMerged(value: plan.value, at: plan.destination),
        ],
      ),
    );
  }

  /// Whether some tile on [board] has a slide that would change it.
  bool hasAnyMove(IBoard<int> board) {
    for (final origin in board.getPositions()) {
      if (board.getValue(origin) == null) continue;
      for (final direction in geometry.getDirections()) {
        final move = SlideTile(origin: origin, direction: direction);
        if (_plan(board, move) != null) return true;
      }
    }
    return false;
  }

  /// Where the tile ends and its value, or null when nothing would change.
  _SlidePlan? _plan(IBoard<int> board, SlideTile move) {
    if (!geometry.getDirections().contains(move.direction)) return null;
    if (!board.getPositions().contains(move.origin)) return null;
    final value = board.getValue(move.origin);
    if (value == null) return null;

    final iterator = board.getLinealIterator(move.direction, geometry)
      ..setActualCoord(move.origin);
    iterator.getNext();
    Coordinate? lastEmpty;
    while (iterator.hasNext()) {
      final next = iterator.getNext();
      final other = board.getValue(next);
      if (other == null) {
        lastEmpty = next;
        continue;
      }
      if (other == value) {
        return _SlidePlan(destination: next, value: value * 2, merged: true);
      }
      break;
    }
    if (lastEmpty == null) return null;
    return _SlidePlan(destination: lastEmpty, value: value, merged: false);
  }
}

final class _SlidePlan {
  const _SlidePlan({
    required this.destination,
    required this.value,
    required this.merged,
  });

  final Coordinate destination;
  final int value;
  final bool merged;
}
