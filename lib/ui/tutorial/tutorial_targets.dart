import 'package:flutter/widgets.dart';

import '../board/hex_board.dart';
import '../board/hex_layout.dart';
import 'tutorial_overlay.dart';

/// Picks what a tutorial points at on the current board, and turns it into
/// screen points.
abstract final class TutorialTargets {
  /// The cells a piece of [components] would cover on the free spot nearest
  /// the board center, or null when it fits nowhere.
  static List<String>? placement({
    required List<String> positions,
    required Set<String> filled,
    required List<String> components,
  }) {
    final open = positions.toSet().difference(filled);
    final anchors = [...open]
      ..sort((a, b) {
        final byDistance = HexLayout.distance(
          '0,0',
          a,
        ).compareTo(HexLayout.distance('0,0', b));
        return byDistance != 0 ? byDistance : a.compareTo(b);
      });
    for (final anchor in anchors) {
      final cells = [for (final c in components) HexLayout.add(anchor, c)];
      if (cells.every(open.contains)) return cells;
    }
    return null;
  }

  /// The tray piece and the cells where it brings a line closest to full,
  /// so moves made one after another complete a line; null when no piece
  /// fits. Lines are the maximal runs of board cells along each axis.
  static ({int piece, List<String> cells})? lineFill({
    required List<String> positions,
    required Set<String> filled,
    required List<List<String>> pieces,
  }) {
    final lines = _lines(positions);
    final open = positions.toSet().difference(filled);
    final anchors = [...positions]..sort();
    ({int piece, List<String> cells})? best;
    (int, int)? bestScore;
    for (final (index, components) in pieces.indexed) {
      for (final anchor in anchors) {
        final cells = [for (final c in components) HexLayout.add(anchor, c)];
        if (!cells.every(open.contains)) continue;
        final after = {...filled, ...cells};
        // Fewest cells left on the nearest line, then most cells put on it.
        var empties = 1 << 30;
        var onLine = 0;
        for (final line in lines) {
          final left = line.where((c) => !after.contains(c)).length;
          final placed = cells.where(line.contains).length;
          if (left < empties || (left == empties && placed > onLine)) {
            empties = left;
            onLine = placed;
          }
        }
        final score = (empties, -onLine);
        if (bestScore == null ||
            score.$1 < bestScore.$1 ||
            (score.$1 == bestScore.$1 && score.$2 < bestScore.$2)) {
          best = (piece: index, cells: cells);
          bestScore = score;
        }
      }
    }
    return best;
  }

  static List<Set<String>> _lines(List<String> positions) {
    final board = positions.toSet();
    final lines = <Set<String>>[];
    // Three directions, one per axis; the other three point backwards.
    for (final axis in HexLayout.directions.take(3)) {
      final back = HexLayout.rotate(axis, 3);
      for (final start in board) {
        if (board.contains(HexLayout.add(start, back))) continue;
        final line = <String>{};
        for (var c = start; board.contains(c); c = HexLayout.add(c, axis)) {
          line.add(c);
        }
        if (line.length > 1) lines.add(line);
      }
    }
    return lines;
  }

  /// The tray piece and the empty cell where its top color joins the most
  /// matching tiles on neighboring stacks, so placements made one after
  /// another grow one color toward a full stack. Stacks list colors bottom
  /// to top. Without any match, the free cell nearest the center. Null when
  /// no cell is empty.
  static ({int piece, String cell})? stackFill({
    required List<String> positions,
    required Map<String, List<String>> stacks,
    required List<List<String>> pieces,
  }) {
    final board = positions.toSet();
    final free =
        [
          for (final cell in positions)
            if (stacks[cell]?.isEmpty ?? true) cell,
        ]..sort((a, b) {
          final byDistance = HexLayout.distance(
            '0,0',
            a,
          ).compareTo(HexLayout.distance('0,0', b));
          return byDistance != 0 ? byDistance : a.compareTo(b);
        });
    if (free.isEmpty || pieces.isEmpty) return null;
    ({int piece, String cell})? best;
    var bestRun = 0;
    for (final (index, colors) in pieces.indexed) {
      if (colors.isEmpty) continue;
      for (final cell in free) {
        var run = _topRun(colors);
        for (final direction in HexLayout.directions) {
          final next = HexLayout.add(cell, direction);
          final stack = stacks[next];
          if (!board.contains(next) || stack == null || stack.isEmpty) {
            continue;
          }
          if (stack.last == colors.last) run += _topRun(stack);
        }
        if (run > bestRun && run > _topRun(colors)) {
          best = (piece: index, cell: cell);
          bestRun = run;
        }
      }
    }
    return best ?? (piece: 0, cell: free.first);
  }

  static int _topRun(List<String> colors) {
    var run = 0;
    for (var i = colors.length - 1; i >= 0 && colors[i] == colors.last; i--) {
      run++;
    }
    return run;
  }

  /// A Merge slide that combines two equal tiles: from a tile to the tile
  /// it merges into. When none can merge yet, a slide after which two can;
  /// failing that, any slide. Null when no tile can move.
  static ({String from, String to, bool merges})? mergeSlide({
    required List<String> positions,
    required Map<String, int> values,
  }) {
    final slides = _slides(positions, values);
    final merge = slides.where((s) => s.merges).firstOrNull;
    if (merge != null) return merge;
    for (final slide in slides) {
      final after = {...values}..remove(slide.from);
      after[slide.to] = values[slide.from]!;
      if (_slides(positions, after).any((s) => s.merges)) return slide;
    }
    return slides.firstOrNull;
  }

  /// Every slide that changes the board, as Merge plays it: a tile moves
  /// until the edge or another tile, merging into an equal one.
  static List<({String from, String to, bool merges})> _slides(
    List<String> positions,
    Map<String, int> values,
  ) {
    final board = positions.toSet();
    final slides = <({String from, String to, bool merges})>[];
    for (final from in [...values.keys]..sort()) {
      for (final direction in HexLayout.directions) {
        String? lastEmpty;
        var merged = false;
        var c = HexLayout.add(from, direction);
        for (; board.contains(c); c = HexLayout.add(c, direction)) {
          final other = values[c];
          if (other == null) {
            lastEmpty = c;
            continue;
          }
          merged = other == values[from];
          break;
        }
        if (merged) {
          slides.add((from: from, to: c, merges: true));
        } else if (lastEmpty != null) {
          slides.add((from: from, to: lastEmpty, merges: false));
        }
      }
    }
    return slides;
  }

  /// Where each Fit piece goes, in tray order, so together they fill the
  /// figure: its rotation (clockwise steps) and cells. A piece's
  /// [preferred] rotation is tried first, then the fewest turns. Null when
  /// the pieces cannot fill what is left.
  static List<({int id, int rotation, List<String> cells})>? fitSolution({
    required List<String> positions,
    required Set<String> filled,
    required List<({int id, List<String> components})> pieces,
    Map<int, int> preferred = const {},
  }) {
    final anchors = [...positions]..sort();
    final plan = <({int id, int rotation, List<String> cells})>[];
    bool solve(int index, Set<String> open) {
      if (index == pieces.length) return open.isEmpty;
      final piece = pieces[index];
      final first = preferred[piece.id];
      final rotations = [
        ?first,
        for (final r in const [0, 1, 5, 2, 4, 3])
          if (r != first) r,
      ];
      for (final rotation in rotations) {
        final shape = [
          for (final c in piece.components) HexLayout.rotate(c, rotation),
        ];
        for (final anchor in anchors) {
          final cells = [for (final c in shape) HexLayout.add(anchor, c)];
          if (!cells.every(open.contains)) continue;
          plan.add((id: piece.id, rotation: rotation, cells: cells));
          if (solve(index + 1, open.difference(cells.toSet()))) return true;
          plan.removeLast();
        }
      }
      return false;
    }

    return solve(0, positions.toSet().difference(filled)) ? plan : null;
  }

  /// The global center of the widget keyed by [key], or null.
  static Offset? centerOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return null;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  /// A drag from the widget keyed by [pieceKey] onto [cells] of the board
  /// keyed by [boardKey], which pulse as ghosts.
  static TutorialPoints? drag({
    required GlobalKey pieceKey,
    required GlobalKey boardKey,
    required List<String>? cells,
  }) {
    final from = centerOf(pieceKey);
    if (from == null || cells == null || cells.isEmpty) return null;
    final located = [for (final c in cells) HexBoard.cellGeometry(boardKey, c)];
    if (located.any((g) => g == null)) return null;
    final centers = [for (final g in located) g!.center];
    final to = centers.reduce((a, b) => a + b) / centers.length.toDouble();
    return TutorialPoints(
      from: from,
      to: to,
      ghosts: centers,
      radius: located.first!.radius,
      skip: skipBelow(located.first!.board),
    );
  }

  /// A move between two board cells, such as Merge's swipe.
  static TutorialPoints? swipe({
    required GlobalKey boardKey,
    required ({String from, String to})? slide,
  }) {
    if (slide == null) return null;
    final from = HexBoard.cellGeometry(boardKey, slide.from);
    final to = HexBoard.cellGeometry(boardKey, slide.to);
    if (from == null || to == null) return null;
    return TutorialPoints(
      from: from.center,
      to: to.center,
      ghosts: [to.center],
      radius: to.radius,
      skip: skipBelow(from.board),
    );
  }

  /// A tap on the widget keyed by [buttonKey], such as Fit's rotate
  /// button: the hand rests on it with no guide line.
  static TutorialPoints? tap({
    required GlobalKey buttonKey,
    required GlobalKey boardKey,
  }) {
    final to = centerOf(buttonKey);
    final board = boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (to == null || board == null || !board.hasSize) return null;
    return TutorialPoints(
      from: to,
      to: to,
      skip: skipBelow(board.localToGlobal(Offset.zero) & board.size),
    );
  }

  /// The SKIP TUTORIAL link sits just under the board.
  static Offset skipBelow(Rect board) =>
      Offset(board.center.dx, board.bottom + 4);
}
