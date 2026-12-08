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

class HexBoard extends StatefulWidget {
  const HexBoard({
    super.key,
    required this.positions,
    this.cells = const {},
    this.highlighted = const {},
    this.ghost = const {},
    this.drawEmpty = true,
    this.gap = defaultGap,
    this.onTapCell,
    this.onSwipeCell,
    this.onHoverCell,
    this.onDropCell,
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
        return GestureDetector(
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
      },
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
  final bool drawEmpty;
  final double gap;
  final _BoardTransform transform;
  final Color emptyColor;
  final Color emptyEdge;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = transform.scale * (1 - gap);
    for (final key in positions) {
      final c = transform.toScreen(key);
      final visual = cells[key];
      if (visual == null) {
        if (drawEmpty) _paintEmpty(canvas, c, radius);
      } else if (visual.stack.isNotEmpty) {
        _paintStack(canvas, c, radius, visual);
      } else {
        _paintTile(canvas, c, radius, visual.fill);
        _paintLabel(canvas, c, radius, visual);
      }
      final ghostColor = ghost[key];
      if (ghostColor != null) {
        canvas.drawPath(
          HexLayout.hexPath(c, radius),
          Paint()..color = ghostColor.withValues(alpha: 0.5),
        );
      }
      if (highlighted.contains(key)) {
        canvas.drawPath(
          HexLayout.hexPath(c, radius * 0.94),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(2, radius * 0.12)
            ..color = highlightColor,
        );
      }
    }
  }

  void _paintEmpty(Canvas canvas, Offset c, double radius) {
    final path = HexLayout.hexPath(c, radius);
    canvas
      ..drawPath(path, Paint()..color = emptyColor)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = emptyEdge.withValues(alpha: 0.5),
      );
  }

  void _paintTile(Canvas canvas, Offset c, double radius, Color fill) {
    final depth = radius * 0.08;
    canvas.drawPath(
      HexLayout.hexPath(c + Offset(0, depth), radius),
      Paint()..color = Color.lerp(fill, Colors.black, 0.35)!,
    );
    final path = HexLayout.hexPath(c, radius);
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(fill, Colors.white, 0.25)!, fill],
        ).createShader(Rect.fromCircle(center: c, radius: radius)),
    );
  }

  void _paintStack(Canvas canvas, Offset c, double radius, CellVisual visual) {
    final layers = visual.stack;
    final step = math.min(radius * 0.12, radius * 0.5 / layers.length);
    final layerRadius = radius * 0.86;
    final base = c + Offset(0, step * (layers.length - 1) / 2);
    for (var i = 0; i < layers.length; i++) {
      _paintTile(canvas, base - Offset(0, step * i), layerRadius, layers[i]);
    }
    _paintLabel(
      canvas,
      base - Offset(0, step * (layers.length - 1)),
      layerRadius,
      visual,
    );
  }

  void _paintLabel(Canvas canvas, Offset c, double radius, CellVisual visual) {
    final label = visual.label;
    if (label == null) return;
    final fontSize = radius * (label.length <= 2 ? 0.75 : 1.6 / label.length);
    final color = visual.fill.computeLuminance() > 0.55
        ? Colors.black87
        : Colors.white;
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, c - Offset(painter.width / 2, painter.height / 2));
    painter.dispose();
  }

  @override
  bool shouldRepaint(_HexBoardPainter old) =>
      old.positions != positions ||
      old.cells != cells ||
      old.highlighted != highlighted ||
      old.ghost != ghost ||
      old.transform.scale != transform.scale ||
      old.transform.origin != transform.origin ||
      old.emptyColor != emptyColor ||
      old.highlightColor != highlightColor;
}
