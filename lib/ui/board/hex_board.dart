import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'cell_visual.dart';
import 'chunky_tiles.dart';
import 'hex_layout.dart';

/// The one hex board used by every screen and by the tray previews.
///
/// It scales the [positions] to fit the available space and reports taps,
/// swipes and hovers as `q,r` cell keys. With [onDropCell] it is also a drag
/// target for [HexPieceDrag] tray pieces: while a piece is dragged over it,
/// the anchor it would land on is reported as the hover, which also works on
/// touch screens.
/// What a dragged tray piece carries: its [id] and the relative cell held
/// under the finger, so the board can turn the cell under the finger into
/// the piece anchor.
final class HexPieceDrag {
  const HexPieceDrag(Object id, String grabbed)
    : _id = id,
      _grabbed = grabbed,
      _readId = null,
      _readGrabbed = null;

  /// Reads the dragged piece and held cell when the drag runs, so a drag that
  /// starts before the next rebuild frame still matches the pointer-down cell.
  const HexPieceDrag.live(this._readId, this._readGrabbed)
    : _id = null,
      _grabbed = '0,0';

  final Object? _id;
  final String _grabbed;
  final Object? Function()? _readId;
  final String Function()? _readGrabbed;

  Object? get id => _readId != null ? _readId() : _id;
  String get grabbed => _readGrabbed != null ? _readGrabbed() : _grabbed;
  bool get isActive => id != null;
}

/// A piece lifted from the board to drag it elsewhere: its [id], the board
/// cell it was held by ([origin]), and its cells relative to that cell.
final class BoardGrab {
  const BoardGrab({
    required this.id,
    required this.origin,
    required this.cells,
  });

  final Object id;
  final String origin;
  final Map<String, CellVisual> cells;
}

/// A Sort chip in flight from the top of the stack at [from] to the top of
/// the stack at [to]; [t] runs from 0 (leaving) to 1 (landed).
final class FlyingChip {
  const FlyingChip({
    required this.from,
    required this.to,
    required this.color,
    required this.t,
  });

  final String from;
  final String to;
  final Color color;
  final double t;
}

/// A flat tile moving in a straight line from [from] to [to]; [t] runs from
/// 0 (leaving) to 1 (landed).
final class SlidingTile {
  const SlidingTile({
    required this.from,
    required this.to,
    required this.visual,
    required this.t,
  });

  final String from;
  final String to;
  final CellVisual visual;
  final double t;
}

class HexBoard extends StatefulWidget {
  const HexBoard({
    super.key,
    required this.positions,
    this.cells = const {},
    this.highlighted = const {},
    this.ghost = const {},
    this.flying,
    this.sliding,
    this.flash = const {},
    this.pop = const {},
    this.drawEmpty = true,
    this.gap = defaultGap,
    this.reserveSide = true,
    this.stackRoom = 0,
    this.onTapCell,
    this.onSwipeCell,
    this.onHoverCell,
    this.onDropCell,
    this.grabAt,
    this.onGrabStarted,
    this.onGrabEnded,
    this.cellScale,
  });

  /// The gap game boards use, which dragged pieces copy.
  static const double defaultGap = 0.06;

  final List<String> positions;
  final Map<String, CellVisual> cells;

  /// Cells outlined with the primary color, for example a selection.
  final Set<String> highlighted;

  /// Translucent preview colors, for example where a piece would land.
  final Map<String, Color> ghost;

  /// A chip drawn above every stack while it moves between two cells.
  final FlyingChip? flying;

  /// A tile drawn above the board while it slides between two cells.
  final SlidingTile? sliding;

  /// Cells covered by a bright burst; the value (0..1) is its strength.
  final Map<String, double> flash;

  /// Scale of the flat tile on each listed cell, for landing bounces.
  final Map<String, double> pop;

  /// Whether empty positions are drawn (off for piece previews).
  final bool drawEmpty;

  /// Space between hexes as a fraction of the hex radius.
  final double gap;

  /// Whether the board shrinks to keep tall Sort stacks inside its box.
  /// Off for drag feedback, whose box must keep the board scale.
  final bool reserveSide;

  /// The most chips a stack can hold on this board, or 0 for boards without
  /// stacks. With it the board always keeps room above its top row for a
  /// full stack, so it never moves as stacks grow.
  final int stackRoom;

  final ValueChanged<String>? onTapCell;

  /// Reports the cell where a drag started and the nearest direction key.
  final void Function(String origin, String direction)? onSwipeCell;
  final ValueChanged<String?>? onHoverCell;

  /// The anchor where a dragged tray piece is dropped: the cell under the
  /// finger minus the piece cell held there. It may lie off the board.
  final ValueChanged<String>? onDropCell;

  /// The piece a drag starting on a cell would lift, or null to keep the
  /// cell still. The lifted piece is dropped like a tray piece, so the board
  /// needs [onDropCell] too.
  final BoardGrab? Function(String cell)? grabAt;
  final ValueChanged<BoardGrab>? onGrabStarted;
  final VoidCallback? onGrabEnded;

  /// Receives the board's pixels per hex radius, so dragged pieces can be
  /// drawn at the same size as the board cells.
  final ValueNotifier<double>? cellScale;

  @override
  State<HexBoard> createState() => _HexBoardState();

  /// Where [cell] of the board keyed by [key] is on screen: its center and
  /// cell radius in global coordinates, and the board's own global rect.
  /// Null while the board is not laid out or has no such cell.
  static ({Offset center, double radius, Rect board})? cellGeometry(
    GlobalKey key,
    String cell,
  ) {
    final state = key.currentState;
    if (state is! _HexBoardState) return null;
    final box = state.context.findRenderObject() as RenderBox?;
    final transform = state._transform;
    if (box == null || !box.hasSize || transform == null) return null;
    if (!state.widget.positions.contains(cell)) return null;
    return (
      center: box.localToGlobal(transform.toScreen(cell)),
      radius: transform.scale * (1 - state.widget.gap),
      board: box.localToGlobal(Offset.zero) & box.size,
    );
  }
}

class _HexBoardState extends State<HexBoard> {
  String? _dragOrigin;
  Offset _drag = Offset.zero;
  String? _dragCell;
  String? Function(Offset local)? _hit;

  /// The last layout's transform, for [HexBoard.cellGeometry].
  _BoardTransform? _transform;

  /// The piece under the pointer that is down, if a drag may lift one.
  BoardGrab? _grab;

  /// Whether a lifted board piece drag is currently active.
  bool _dragging = false;

  void _press(String? cell) {
    if (_dragging) return;
    _grab = cell == null ? null : widget.grabAt!(cell);
  }

  void _release() {
    if (!_dragging) _grab = null;
  }

  void _previewAt(String? key) {
    if (key == _dragCell) return;
    _dragCell = key;
    widget.onHoverCell?.call(key);
  }

  /// The anchor that puts the held piece cell on the cell under the finger.
  String? _anchorFor(DragTargetDetails<HexPieceDrag> details) {
    final cell = _cellAtGlobal(details.offset);
    if (cell == null) return null;
    final held = HexLayout.parse(details.data.grabbed);
    return HexLayout.add(cell, HexLayout.encode(-held.q, -held.r));
  }

  String? _cellAtGlobal(Offset global) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return _hit?.call(box.globalToLocal(global));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final transform = _BoardTransform.fit(
          widget.positions,
          size,
          gap: widget.gap,
          reserveSide: widget.reserveSide,
          stackRoom: widget.stackRoom,
          stacks: {
            for (final MapEntry(:key, :value) in widget.cells.entries)
              if (value.stack.length > 1) key: value.stack.length,
          },
        );
        final positionSet = widget.positions.toSet();
        String? hit(Offset local) {
          final key = HexLayout.keyAt(transform.toUnit(local));
          return positionSet.contains(key) ? key : null;
        }

        _hit = hit;
        _transform = transform;
        widget.cellScale?.value = transform.scale;

        final interactive =
            widget.onTapCell != null || widget.onSwipeCell != null;
        // The board paints on its own layer, so animations elsewhere on the
        // screen do not paint every cell again.
        Widget board = RepaintBoundary(
          child: CustomPaint(
            size: size,
            painter: _HexBoardPainter(
              positions: widget.positions,
              cells: widget.cells,
              highlighted: widget.highlighted,
              ghost: widget.ghost,
              flying: widget.flying,
              sliding: widget.sliding,
              flash: widget.flash,
              pop: widget.pop,
              drawEmpty: widget.drawEmpty,
              gap: widget.gap,
              transform: transform,
            ),
          ),
        );
        if (widget.onHoverCell != null && widget.onDropCell == null) {
          board = MouseRegion(
            onHover: (event) => widget.onHoverCell!(hit(event.localPosition)),
            onExit: (_) => widget.onHoverCell!(null),
            child: board,
          );
        }
        if (widget.onDropCell != null) {
          final painted = board;
          board = DragTarget<HexPieceDrag>(
            onWillAcceptWithDetails: (details) => details.data.isActive,
            onMove: (details) =>
                _previewAt(details.data.isActive ? _anchorFor(details) : null),
            onLeave: (_) => _previewAt(null),
            onAcceptWithDetails: (details) {
              final key = details.data.isActive ? _anchorFor(details) : null;
              _previewAt(null);
              if (key != null) widget.onDropCell!(key);
            },
            builder: (_, _, _) => painted,
          );
        }
        if (interactive) {
          board = GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: widget.onTapCell == null
                ? null
                : (details) {
                    final key = hit(details.localPosition);
                    if (key != null) widget.onTapCell!(key);
                  },
            onPanStart: widget.onSwipeCell == null
                ? null
                : (details) {
                    _dragOrigin = hit(details.localPosition);
                    _drag = Offset.zero;
                  },
            onPanUpdate: widget.onSwipeCell == null
                ? null
                : (details) => _drag += details.delta,
            onPanEnd: widget.onSwipeCell == null
                ? null
                : (_) {
                    final origin = _dragOrigin;
                    _dragOrigin = null;
                    if (origin == null || _drag.distance < 12) return;
                    widget.onSwipeCell!(
                      origin,
                      HexLayout.nearestDirection(_drag),
                    );
                  },
            child: board,
          );
        }
        if (widget.grabAt == null) return board;
        return Draggable<HexPieceDrag>(
          data: HexPieceDrag.live(() => _grab?.id, () => '0,0'),
          maxSimultaneousDrags: 1,
          dragAnchorStrategy: pointerDragAnchorStrategy,
          feedback: Builder(
            builder: (_) {
              final grab = _grab;
              final currentTransform = _transform;
              if (grab == null || currentTransform == null) {
                return const SizedBox.shrink();
              }
              return _grabFeedback(grab, currentTransform.scale);
            },
          ),
          onDragStarted: () {
            final grab = _grab;
            if (grab == null) return;
            _dragging = true;
            widget.onGrabStarted?.call(grab);
          },
          onDraggableCanceled: (_, _) => _previewAt(null),
          onDragEnd: (_) {
            final hadGrab = _dragging;
            _dragging = false;
            _grab = null;
            _previewAt(null);
            if (hadGrab) widget.onGrabEnded?.call();
          },
          // Inside the draggable, so it sees the press first.
          child: Listener(
            onPointerDown: (event) => _press(hit(event.localPosition)),
            onPointerUp: (_) => _release(),
            onPointerCancel: (_) => _release(),
            child: board,
          ),
        );
      },
    );
  }

  /// The lifted piece at board scale, moved so the held cell is the pointer.
  Widget _grabFeedback(BoardGrab grab, double scale) {
    final keys = grab.cells.keys.toList();
    final bounds = HexLayout.bounds(keys);
    final size = Size(bounds.width * scale, bounds.height * scale);
    final held = size.center(Offset.zero) - bounds.center * scale;
    return IgnorePointer(
      child: Transform.translate(
        offset: -held,
        child: Opacity(
          opacity: 0.85,
          child: SizedBox.fromSize(
            size: size,
            child: HexBoard(
              positions: keys,
              cells: grab.cells,
              drawEmpty: false,
              reserveSide: false,
            ),
          ),
        ),
      ),
    );
  }
}

/// Maps unit-radius layout coordinates to the widget box and back.
final class _BoardTransform {
  const _BoardTransform(this.scale, this.origin);

  /// Fits [positions] into [size]. Tiles stay inside their cells; with
  /// [reserveSide] it also leaves room above for the chips of [stacks]
  /// (cell key to chip count), or for full stacks of [stackRoom] chips.
  factory _BoardTransform.fit(
    List<String> positions,
    Size size, {
    double gap = 0,
    bool reserveSide = true,
    int stackRoom = 0,
    Map<String, int> stacks = const {},
  }) {
    if (positions.isEmpty || size.isEmpty) {
      return const _BoardTransform(1, Offset.zero);
    }
    var bounds = HexLayout.bounds(positions);
    if (reserveSide) {
      // A board with stack room plans for at least a full run on every cell so
      // its scale stays steady up to [stackRoom], while expanding if a mixed
      // stack grows taller than [stackRoom] so top-row towers never overflow.
      final planned = stackRoom > 1
          ? {
              for (final key in positions)
                key: math.max(stackRoom, stacks[key] ?? 0),
            }
          : stacks;
      for (final MapEntry(:key, value: count) in planned.entries) {
        if (!positions.contains(key)) continue;
        // Chip rise in radius units, from ChunkyTiles.chipStep.
        final rise = ChunkyTiles.chipStep(1, count) * (count - 1) * (1 - gap);
        final top = HexLayout.center(key).dy - 1 - rise;
        if (top < bounds.top) {
          bounds = Rect.fromLTRB(bounds.left, top, bounds.right, bounds.bottom);
        }
      }
    }
    final box = Offset.zero & size;
    final scale = math.min(
      box.width / bounds.width,
      box.height / bounds.height,
    );
    return _BoardTransform(scale, box.center - bounds.center * scale);
  }

  final double scale;
  final Offset origin;

  Offset toScreen(String key) => origin + HexLayout.center(key) * scale;

  Offset toUnit(Offset local) => (local - origin) / scale;
}

class _HexBoardPainter extends CustomPainter {
  _HexBoardPainter({
    required this.positions,
    required this.cells,
    required this.highlighted,
    required this.ghost,
    required this.flying,
    required this.sliding,
    required this.flash,
    required this.pop,
    required this.drawEmpty,
    required this.gap,
    required this.transform,
  });

  final List<String> positions;
  final Map<String, CellVisual> cells;
  final Set<String> highlighted;
  final Map<String, Color> ghost;
  final FlyingChip? flying;
  final SlidingTile? sliding;
  final Map<String, double> flash;
  final Map<String, double> pop;
  final bool drawEmpty;
  final double gap;
  final _BoardTransform transform;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = transform.scale * (1 - gap);
    // Stacks rise above their cell, so they are painted after every cell,
    // from the top of the screen down: a lower stack covers the one behind.
    final stacks = <(Offset, CellVisual)>[];
    // Flat empty cells first, then tiles from the top row down: a tile's
    // side shows over the empty cells below it and under the next tile.
    for (final key in positions) {
      if (_showsEmpty(key)) {
        ChunkyTiles.paintEmpty(canvas, transform.toScreen(key), radius);
      }
    }
    final ordered = [...positions]
      ..sort((a, b) => HexLayout.parse(a).r.compareTo(HexLayout.parse(b).r));
    for (final key in ordered) {
      final c = transform.toScreen(key);
      final visual = cells[key];
      if (visual == null) {
        continue;
      } else if (visual.stack.isNotEmpty) {
        stacks.add((c, visual));
      } else {
        final scale = pop[key] ?? 1;
        if (scale > 0) _paintFace(canvas, c, radius * scale, visual);
      }
    }
    // Lower rows are painted last, so their sides cover the faces behind.
    stacks.sort((a, b) => a.$1.dy.compareTo(b.$1.dy));
    for (final (c, visual) in stacks) {
      _paintStack(canvas, c, radius, visual.stack);
    }
    final chip = flying;
    if (chip != null) _paintFlying(canvas, radius, chip);
    for (final key in positions) {
      final c = transform.toScreen(key);
      final ghostColor = ghost[key];
      if (ghostColor != null) {
        canvas.drawPath(
          HexLayout.hexPath(c, radius),
          Paint()..color = ghostColor.withValues(alpha: 0.55),
        );
      }
      if (highlighted.contains(key)) {
        canvas.drawPath(
          HexLayout.hexPath(c, radius * 0.94),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = _px(radius * 0.1)
            ..color = _RetroInk.gold,
        );
      }
    }
    _paintEffects(canvas, radius);
  }

  /// Whether the flat empty cell shows at [key]: always under a stack, and
  /// on boards where the cell is empty or its tile is bouncing.
  bool _showsEmpty(String key) {
    final visual = cells[key];
    if (visual != null && visual.stack.isNotEmpty) return true;
    if (!drawEmpty) return false;
    return visual == null || (pop[key] ?? 1) != 1;
  }

  /// One chunky tile with its value label, if any.
  void _paintFace(Canvas canvas, Offset c, double radius, CellVisual visual) {
    ChunkyTiles.paintTile(canvas, c, radius, visual.fill);
    _paintLabel(canvas, c, radius, visual);
  }

  /// Draws the sliding tile and the line bursts above every cell.
  void _paintEffects(Canvas canvas, double radius) {
    final slide = sliding;
    if (slide != null) {
      final t = Curves.easeInOutCubic.transform(slide.t);
      final at = Offset.lerp(
        transform.toScreen(slide.from),
        transform.toScreen(slide.to),
        t,
      )!;
      _paintFace(canvas, at, radius, slide.visual);
    }
    for (final MapEntry(:key, value: strength) in flash.entries) {
      if (strength <= 0) continue;
      canvas.drawPath(
        HexLayout.hexPath(
          transform.toScreen(key),
          radius * (1.25 - 0.25 * strength),
        ),
        Paint()..color = _RetroInk.cream.withValues(alpha: strength * 0.9),
      );
    }
  }

  /// Whole logical pixels, never below one.
  static double _px(double v) => math.max(1, v.roundToDouble());

  /// The chip radius of a stack on a cell of [radius]: the bottom chip
  /// covers its whole cell.
  static double _chipRadius(double radius) => radius;

  /// Center of chip [index] in a stack of [count] chips on the cell at [c].
  /// The bottom chip fills the cell; each chip above rises by enough to
  /// show its side, so the stack reads as a tower.
  static Offset _chipCenter(Offset c, double radius, int count, int index) {
    final step = ChunkyTiles.chipStep(radius, count);
    return c - Offset(0, step * index);
  }

  /// Draws [chip] on an arc from the top of its source stack, which no
  /// longer holds it, to the slot above the top of its target stack.
  void _paintFlying(Canvas canvas, double radius, FlyingChip chip) {
    final fromCount = (cells[chip.from]?.stack.length ?? 0) + 1;
    final toCount = (cells[chip.to]?.stack.length ?? 0) + 1;
    final start = _chipCenter(
      transform.toScreen(chip.from),
      radius,
      fromCount,
      fromCount - 1,
    );
    final end = _chipCenter(
      transform.toScreen(chip.to),
      radius,
      toCount,
      toCount - 1,
    );
    final t = Curves.easeInOut.transform(chip.t);
    final lift = Offset(0, math.sin(math.pi * t) * radius * 0.8);
    final at = Offset.lerp(start, end, t)! - lift;
    ChunkyTiles.paintTile(canvas, at, _chipRadius(radius), chip.color);
  }

  /// Draws a chip stack from the bottom up, each chip with its side, so a
  /// tall stack overflows the top of its cell.
  void _paintStack(Canvas canvas, Offset c, double radius, List<Color> layers) {
    for (var i = 0; i < layers.length; i++) {
      ChunkyTiles.paintTile(
        canvas,
        _chipCenter(c, radius, layers.length, i),
        _chipRadius(radius),
        layers[i],
      );
    }
  }

  void _paintLabel(Canvas canvas, Offset c, double radius, CellVisual visual) {
    final label = visual.label;
    if (label == null) return;
    final fontSize = math.max(
      6.0,
      radius * (label.length <= 2 ? 0.5 : 1.2 / label.length),
    );
    TextPainter build(Color color) => TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: 'PressStart2P',
          fontSize: fontSize,
          color: color,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final shadow = build(ChunkyTiles.outline);
    final text = build(_RetroInk.cream);
    final at = c - Offset(text.width / 2, text.height / 2);
    final drop = fontSize >= 8 ? 2.0 : 1.0;
    shadow.paint(canvas, at + Offset(drop, drop));
    text.paint(canvas, at);
    shadow.dispose();
    text.dispose();
  }

  @override
  bool shouldRepaint(_HexBoardPainter old) =>
      old.positions != positions ||
      old.cells != cells ||
      old.highlighted != highlighted ||
      old.ghost != ghost ||
      old.flying != flying ||
      old.sliding != sliding ||
      old.flash != flash ||
      old.pop != pop ||
      old.drawEmpty != drawEmpty ||
      old.gap != gap ||
      old.transform.scale != transform.scale ||
      old.transform.origin != transform.origin;
}

/// Local retro palette used by the painter.
abstract final class _RetroInk {
  static const cream = Color(0xFFF4EBD0);
  static const gold = Color(0xFFF2B233);
}
