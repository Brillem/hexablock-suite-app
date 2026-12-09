import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'cell_visual.dart';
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
  const HexPieceDrag(this.id, this.grabbed);

  final Object id;
  final String grabbed;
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
}

class _HexBoardState extends State<HexBoard> {
  String? _dragOrigin;
  Offset _drag = Offset.zero;
  String? _dragCell;
  String? Function(Offset local)? _hit;

  /// The piece under the pointer that is down, if a drag may lift one.
  BoardGrab? _grab;

  /// Whether the pointer that is down rests on a cell nothing can lift. The
  /// rebuild it causes lands before the drag slop, so no drag starts.
  bool _still = false;

  void _press(String? cell) {
    final grab = cell == null ? null : widget.grabAt!(cell);
    setState(() {
      _grab = grab;
      _still = grab == null;
    });
  }

  void _release() {
    if (_still) setState(() => _still = false);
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
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final transform = _BoardTransform.fit(widget.positions, size);
        final positionSet = widget.positions.toSet();
        String? hit(Offset local) {
          final key = HexLayout.keyAt(transform.toUnit(local));
          return positionSet.contains(key) ? key : null;
        }

        _hit = hit;
        widget.cellScale?.value = transform.scale;

        final interactive =
            widget.onTapCell != null || widget.onSwipeCell != null;
        Widget board = CustomPaint(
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
            emptyColor: scheme.surfaceContainerHighest,
            emptyEdge: scheme.outlineVariant,
            highlightColor: scheme.primary,
          ),
        );
        if (widget.onHoverCell != null) {
          board = MouseRegion(
            onHover: (event) => widget.onHoverCell!(hit(event.localPosition)),
            onExit: (_) => widget.onHoverCell!(null),
            child: board,
          );
        }
        if (widget.onDropCell != null) {
          final painted = board;
          board = DragTarget<HexPieceDrag>(
            onMove: (details) => _previewAt(_anchorFor(details)),
            onLeave: (_) => _previewAt(null),
            onAcceptWithDetails: (details) {
              final key = _anchorFor(details);
              _previewAt(null);
              if (key != null) widget.onDropCell!(key);
            },
            builder: (_, _, _) => painted,
          );
        }
        if (!interactive) return board;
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
        if (widget.grabAt == null) return board;
        final grab = _grab;
        return Draggable<HexPieceDrag>(
          data: grab == null ? null : HexPieceDrag(grab.id, '0,0'),
          maxSimultaneousDrags: _still ? 0 : 1,
          dragAnchorStrategy: pointerDragAnchorStrategy,
          feedback: grab == null
              ? const SizedBox.shrink()
              : _grabFeedback(grab, transform.scale),
          onDragStarted: () {
            if (grab != null) widget.onGrabStarted?.call(grab);
          },
          onDragEnd: (_) => widget.onGrabEnded?.call(),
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
              gap: widget.gap,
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

  factory _BoardTransform.fit(List<String> positions, Size size) {
    if (positions.isEmpty || size.isEmpty) {
      return const _BoardTransform(1, Offset.zero);
    }
    final bounds = HexLayout.bounds(positions);
    final scale = math.min(
      size.width / bounds.width,
      size.height / bounds.height,
    );
    final origin = size.center(Offset.zero) - bounds.center * scale;
    return _BoardTransform(scale, origin);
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
    required this.emptyColor,
    required this.emptyEdge,
    required this.highlightColor,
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
  final Color emptyColor;
  final Color emptyEdge;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = transform.scale * (1 - gap);
    // Stacks rise above their cell, so they are painted after every cell,
    // from the top of the screen down: a lower stack covers the one behind.
    final stacks = <(Offset, CellVisual)>[];
    for (final key in positions) {
      final c = transform.toScreen(key);
      final visual = cells[key];
      if (visual == null) {
        if (drawEmpty) _paintEmpty(canvas, c, radius);
      } else if (visual.stack.isNotEmpty) {
        _paintEmpty(canvas, c, radius);
        stacks.add((c, visual));
      } else {
        final scale = pop[key] ?? 1;
        if (scale != 1 && drawEmpty) _paintEmpty(canvas, c, radius);
        if (scale > 0) {
          _paintTile(canvas, c, radius * scale, visual.fill);
          _paintLabel(canvas, c, radius * scale, visual);
        }
      }
    }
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
      _paintTile(canvas, at, radius, slide.visual.fill);
      _paintLabel(canvas, at, radius, slide.visual);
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

  void _paintEmpty(Canvas canvas, Offset c, double radius) {
    final outline = _px(radius * 0.06);
    final outer = HexLayout.hexPath(c, radius * 0.96);
    final inner = HexLayout.hexPath(c, radius * 0.96 - outline);
    canvas
      ..drawPath(outer, Paint()..color = _RetroInk.outline)
      ..drawPath(inner, Paint()..color = _RetroInk.feltRim)
      ..drawPath(
        HexLayout.hexPath(c + Offset(0, outline), radius * 0.96 - outline * 2),
        Paint()..color = _RetroInk.felt,
      );
  }

  /// Draws one flat pixel token: hard shadow, outline, fill, one bottom band.
  void _paintTile(
    Canvas canvas,
    Offset c,
    double radius,
    Color fill, {
    bool shadow = true,
  }) {
    final outline = _px(radius * 0.06);
    if (shadow) {
      canvas.drawPath(
        HexLayout.hexPath(c + Offset(0, _px(radius * 0.08)), radius),
        Paint()..color = Colors.black.withValues(alpha: 0.55),
      );
    }
    canvas.drawPath(
      HexLayout.hexPath(c, radius),
      Paint()..color = _RetroInk.outline,
    );
    final body = HexLayout.hexPath(c, radius - outline);
    canvas.drawPath(body, Paint()..color = fill);
    final inner = radius - outline;
    final half = inner * 0.866;
    canvas
      ..save()
      ..clipPath(body)
      ..drawRect(
        Rect.fromLTRB(
          c.dx - inner,
          c.dy + half - half * 2 * 0.18,
          c.dx + inner,
          c.dy + half,
        ),
        Paint()..color = Color.lerp(fill, Colors.black, 0.25)!,
      )
      ..restore();
  }

  /// Center of chip [index] in a stack of [count] chips on the cell at [c].
  /// Very tall stacks are compressed so they never climb past one cell.
  static Offset _chipCenter(Offset c, double radius, int count, int index) {
    final side = math.max(2.0, radius * 0.08);
    final rise = math.min(radius, math.max(0, count - 1) * side * 1.5);
    final step = count > 1 ? rise / (count - 1) : 0.0;
    return c - Offset(0, side / 2 + step * index);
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
    _paintTile(canvas, at, radius * 0.92, chip.color);
  }

  /// Draws a chip stack: the bottom chip fills the cell and each chip above
  /// rises a little, so a tall stack overflows the top of its cell.
  void _paintStack(Canvas canvas, Offset c, double radius, List<Color> layers) {
    final slab = radius * 0.92;
    final side = math.max(2.0, radius * 0.08);
    for (var i = 0; i < layers.length; i++) {
      final center = _chipCenter(c, radius, layers.length, i);
      final isTop = i == layers.length - 1;
      canvas.drawPath(
        HexLayout.hexPath(center + Offset(0, side), slab),
        Paint()..color = _RetroInk.outline,
      );
      if (isTop) {
        canvas.drawPath(
          HexLayout.hexPath(center + Offset(0, side - 1), slab - 1),
          Paint()..color = Color.lerp(layers[i], Colors.black, 0.4)!,
        );
        _paintTile(canvas, center, slab, layers[i], shadow: false);
      } else {
        canvas
          ..drawPath(
            HexLayout.hexPath(center + Offset(0, side * 0.6), slab - 1),
            Paint()..color = Color.lerp(layers[i], Colors.black, 0.4)!,
          )
          ..drawPath(
            HexLayout.hexPath(center, slab - 1),
            Paint()..color = layers[i],
          );
      }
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
    final shadow = build(_RetroInk.outline);
    final text = build(_RetroInk.cream);
    final at = c - Offset(text.width / 2, text.height / 2);
    shadow.paint(canvas, at + const Offset(1, 1));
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
      old.transform.scale != transform.scale ||
      old.transform.origin != transform.origin ||
      old.emptyColor != emptyColor ||
      old.highlightColor != highlightColor;
}

/// Local retro palette used by the painter.
abstract final class _RetroInk {
  static const outline = Color(0xFF0A0612);
  static const felt = Color(0xFF0B2F25);
  static const feltRim = Color(0xFF082219);
  static const cream = Color(0xFFF4EBD0);
  static const gold = Color(0xFFF2B233);
}
