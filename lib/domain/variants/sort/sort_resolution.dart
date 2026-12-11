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

/// Cascades same-color top runs between neighbors, completes top runs of
/// [Stack.capacity] tiles and refills the tray.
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
    step = _completeStacks(context, events, changedAt, step);
    for (var i = 0; i < maxTransfers; i++) {
      final transfer = _nextTransfer(context, changedAt);
      if (transfer == null) break;
      events.add(transfer.apply(context));
      step++;
      changedAt[transfer.from] = step;
      changedAt[transfer.to] = step;
      step = _completeStacks(context, events, changedAt, step);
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

  /// The transfer to run next, or null when the board has converged.
  ///
  /// Prioritizes the transfer targeting the largest matching top run so a
  /// stack adjacent to multiple matching neighbors always completes or feeds
  /// the largest one first. Ties break deterministically by recency, total
  /// target stack height, transfer amount and board order.
  _Transfer? _nextTransfer(
    SortContext context,
    Map<Coordinate, int> changedAt,
  ) {
    final board = context.board;
    final positions = board.getPositions();
    final order = {for (var i = 0; i < positions.length; i++) positions[i]: i};
    _Transfer? best;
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
        final transfer = _between(a, first, b, second, changedAt, order);
        if (transfer == null) continue;
        if (best == null || _isBetterTransfer(transfer, best)) {
          best = transfer;
        }
      }
    }
    return best;
  }

  /// Moves the shorter top run onto the longer one, bounded by the target's
  /// remaining capacity for its top color. Ties break deterministically by
  /// recency, total stack height and board order.
  _Transfer? _between(
    Coordinate a,
    Stack first,
    Coordinate b,
    Stack second,
    Map<Coordinate, int> changedAt,
    Map<Coordinate, int> order,
  ) {
    final towardA = _prefersFirstAsTarget(
      first.topRunLength - second.topRunLength,
      (changedAt[a] ?? 0) - (changedAt[b] ?? 0),
      first.length - second.length,
      order[a]! - order[b]!,
    );
    final from = towardA ? b : a;
    final to = towardA ? a : b;
    final source = towardA ? second : first;
    final target = towardA ? first : second;
    final needed = target.remainingTopRunCapacity;
    final amount = source.topRunLength < needed ? source.topRunLength : needed;
    if (amount <= 0) return null;
    return _Transfer(
      from: from,
      to: to,
      amount: amount,
      targetTopRunLength: target.topRunLength,
      targetLength: target.length,
      recency: _max(changedAt[a] ?? 0, changedAt[b] ?? 0),
      fromOrder: order[from]!,
      toOrder: order[to]!,
    );
  }

  /// True when the first non-zero difference favors the first stack as target.
  bool _prefersFirstAsTarget(int runs, int recency, int lengths, int orders) {
    if (runs != 0) return runs > 0;
    if (recency != 0) return recency > 0;
    if (lengths != 0) return lengths > 0;
    return orders > 0;
  }

  /// Strict total order on candidate transfers for deterministic selection.
  bool _isBetterTransfer(_Transfer candidate, _Transfer best) {
    if (candidate.targetTopRunLength != best.targetTopRunLength) {
      return candidate.targetTopRunLength > best.targetTopRunLength;
    }
    if (candidate.recency != best.recency) {
      return candidate.recency > best.recency;
    }
    if (candidate.targetLength != best.targetLength) {
      return candidate.targetLength > best.targetLength;
    }
    if (candidate.amount != best.amount) {
      return candidate.amount > best.amount;
    }
    if (candidate.toOrder != best.toOrder) {
      return candidate.toOrder < best.toOrder;
    }
    return candidate.fromOrder < best.fromOrder;
  }

  /// Clears every completed top run of [Stack.capacity] consecutive tiles,
  /// preserving lower layers so they immediately re-enter the cascade.
  int _completeStacks(
    SortContext context,
    List<GameEvent> events,
    Map<Coordinate, int> changedAt,
    int step,
  ) {
    final board = context.board;
    var currentStep = step;
    for (final cell in board.getPositions()) {
      final stack = board.getValue(cell);
      if (stack == null) continue;
      while (stack.isFull) {
        final color = stack.removeCompletedTopRun();
        events.add(StackCompleted(color: color, at: cell));
        context.goalsDone++;
        currentStep++;
        changedAt[cell] = currentStep;
      }
      if (stack.isEmpty) {
        board.setValue(cell, null);
      }
    }
    return currentStep;
  }

  int _max(int a, int b) => a > b ? a : b;
}

/// Moves [amount] top tiles from the stack at [from] onto the one at [to].
final class _Transfer {
  const _Transfer({
    required this.from,
    required this.to,
    required this.amount,
    required this.targetTopRunLength,
    required this.targetLength,
    required this.recency,
    required this.fromOrder,
    required this.toOrder,
  });

  final Coordinate from;
  final Coordinate to;
  final int amount;
  final int targetTopRunLength;
  final int targetLength;
  final int recency;
  final int fromOrder;
  final int toOrder;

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
