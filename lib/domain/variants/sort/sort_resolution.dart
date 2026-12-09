import '../../cells/stack.dart';
import '../../events/game_event.dart';
import '../../events/stack_completed.dart';
import '../../events/stack_transferred.dart';
import '../../game/game_outcome.dart';
import '../../game/turn_step_result.dart';
import '../../geometry/coordinate.dart';
import '../../geometry/i_geometry.dart';
import '../../pieces/piece_source.dart';
import '../../rules/i_resolution_model.dart';
import 'sort_context.dart';

/// Cascades same-color top runs between neighbors, completes full stacks and
/// refills the tray.
final class SortResolution implements IResolutionModel<Stack, SortContext> {
  SortResolution({required this.geometry, required this.pieceSource});

  final IGeometry geometry;
  final PieceSource<Stack> pieceSource;

  /// Safety bound on transfers per turn; real cascades stop far earlier.
  static const maxTransfers = 1000;

  @override
  TurnStepResult<SortContext> checkResolution(SortContext context) {
    final events = <GameEvent>[];
    final changedAt = <Coordinate, int>{};
    var step = 0;
    _completeStacks(context, events);
    for (var i = 0; i < maxTransfers; i++) {
      final transfer = _nextTransfer(context, changedAt);
      if (transfer == null) break;
      events.add(transfer.apply(context));
      step++;
      changedAt[transfer.from] = step;
      changedAt[transfer.to] = step;
      _completeStacks(context, events);
    }
    if (context.isTrayEmpty()) {
      context.refillTray(pieceSource.getNextPieces());
    }
    return TurnStepResult(context: context, events: events);
  }

  /// Victory at the goal count; defeat once no empty cell is left.
  @override
  GameOutcome checkEndGame(SortContext context) {
    if (context.goalsDone >= context.goalsTarget) return GameOutcome.victory;
    final board = context.board;
    final hasEmptyCell = board.getPositions().any(
      (cell) => board.getValue(cell)?.isEmpty ?? true,
    );
    return hasEmptyCell ? GameOutcome.playing : GameOutcome.defeat;
  }

  /// The transfer to run next, or null when the board is stable.
  ///
  /// Pairs touching the most recently changed cell go first, so the cascade
  /// follows the last move; among equals the board order decides.
  _Transfer? _nextTransfer(
    SortContext context,
    Map<Coordinate, int> changedAt,
  ) {
    final board = context.board;
    final positions = board.getPositions();
    final order = {for (var i = 0; i < positions.length; i++) positions[i]: i};
    _Transfer? best;
    var bestRecency = -1;
    for (final a in positions) {
      final first = board.getValue(a);
      if (first == null || first.isEmpty) continue;
      final neighbors = board.getNeighborhoodIterator(a, geometry);
      while (neighbors.hasNext()) {
        final b = neighbors.getNext();
        if (order[b]! <= order[a]!) continue;
        final second = board.getValue(b);
        if (second == null || second.isEmpty || second.top != first.top) {
          continue;
        }
        final transfer = _between(a, first, b, second, changedAt);
        if (transfer == null) continue;
        final recency = _max(changedAt[a] ?? 0, changedAt[b] ?? 0);
        if (recency > bestRecency) {
          best = transfer;
          bestRecency = recency;
        }
      }
    }
    return best;
  }

  /// Moves the shorter top run onto the longer one; a tie flows toward the
  /// most recently changed cell, then toward the taller stack, then to [b].
  _Transfer? _between(
    Coordinate a,
    Stack first,
    Coordinate b,
    Stack second,
    Map<Coordinate, int> changedAt,
  ) {
    final towardA = _compare(
      first.topRunLength - second.topRunLength,
      (changedAt[a] ?? 0) - (changedAt[b] ?? 0),
      first.length - second.length,
    );
    final from = towardA ? b : a;
    final to = towardA ? a : b;
    final source = towardA ? second : first;
    final target = towardA ? first : second;
    final room = Stack.capacity - target.length;
    final amount = source.topRunLength < room ? source.topRunLength : room;
    if (amount > 0) return _Transfer(from: from, to: to, amount: amount);
    // The target is full: the run never flows back toward the shorter run.
    return null;
  }

  /// True when the first non-zero difference favors the first stack.
  bool _compare(int runs, int recency, int lengths) {
    if (runs != 0) return runs > 0;
    if (recency != 0) return recency > 0;
    return lengths > 0;
  }

  /// Clears every stack holding [Stack.capacity] tiles of one color.
  void _completeStacks(SortContext context, List<GameEvent> events) {
    final board = context.board;
    for (final cell in board.getPositions()) {
      final stack = board.getValue(cell);
      if (stack == null || stack.topRunLength < Stack.capacity) continue;
      events.add(StackCompleted(color: stack.top!, at: cell));
      board.setValue(cell, null);
      context.goalsDone++;
    }
  }

  int _max(int a, int b) => a > b ? a : b;
}

/// Moves [amount] top tiles from the stack at [from] onto the one at [to].
final class _Transfer {
  const _Transfer({required this.from, required this.to, required this.amount});

  final Coordinate from;
  final Coordinate to;
  final int amount;

  /// Moves the tiles and reports what moved.
  StackTransferred apply(SortContext context) {
    final source = context.board.getValue(from)!;
    final target = context.board.getValue(to)!;
    final color = source.top!;
    for (var i = 0; i < amount; i++) {
      target.addColor(source.removeColor());
    }
    if (source.isEmpty) context.board.setValue(from, null);
    return StackTransferred(from: from, to: to, color: color, amount: amount);
  }
}
