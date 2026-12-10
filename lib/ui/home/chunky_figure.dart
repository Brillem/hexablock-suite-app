import 'package:flutter/widgets.dart';

import '../theme/retro_palette.dart';

/// How the cells of a [ChunkyFigure] are arranged.
enum ChunkyFigureKind {
  /// Neighboring pointy-top hexes fused into one outlined block.
  block,

  /// Hexes piled on top of each other, like a Sort stack.
  stack,
}

/// A small chunky hex figure: black outline, colored face and a darker side
/// below it. It is the Home cards' illustration, not a game board.
class ChunkyFigure extends StatelessWidget {
  const ChunkyFigure.block({
    super.key,
    required List<(int, int)> this.cells,
    required this.color,
  }) : kind = ChunkyFigureKind.block,
       count = 0;

  const ChunkyFigure.stack({
    super.key,
    required this.count,
    required this.color,
  }) : kind = ChunkyFigureKind.stack,
       cells = null;

  final ChunkyFigureKind kind;

  /// Axial (q, r) cells of a block figure.
  final List<(int, int)>? cells;

  /// Number of hexes of a stack figure.
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final painter = switch (kind) {
      ChunkyFigureKind.block => _FigurePainter.block(cells!, color),
      ChunkyFigureKind.stack => _FigurePainter.stack(count, color),
    };
    return CustomPaint(painter: painter, child: const SizedBox.expand());
  }
}

class _FigurePainter extends CustomPainter {
  _FigurePainter._({
    required this.centers,
    required this.cellSize,
    required this.side,
    required this.color,
    required this.stacked,
  });

  /// Cells of 24x28 placed on the pointy-top axial grid.
  factory _FigurePainter.block(List<(int, int)> cells, Color color) =>
      _FigurePainter._(
        centers: [
          for (final (q, r) in cells) Offset(q * 24.0 + r * 12.0, r * 21.0),
        ],
        cellSize: const Size(24, 28),
        side: 4,
        color: color,
        stacked: false,
      );

  /// Cells of 30x35, each 7 px above the one before.
  factory _FigurePainter.stack(int count, Color color) => _FigurePainter._(
    centers: [for (var i = 0; i < count; i++) Offset(0, -7.0 * i)],
    cellSize: const Size(30, 35),
    side: 5,
    color: color,
    stacked: true,
  );

  static const _outline = 2.0;

  final List<Offset> centers;
  final Size cellSize;
  final double side;
  final Color color;
  final bool stacked;

  @override
  void paint(Canvas canvas, Size size) {
    if (centers.isEmpty) return;
    // Bounding box of the figure, outline and side included.
    var bounds = Rect.zero;
    for (final (index, center) in centers.indexed) {
      final cell = Rect.fromCenter(
        center: center,
        width: cellSize.width,
        height: cellSize.height,
      ).inflate(_outline);
      final withSide = cell.expandToInclude(cell.translate(0, side));
      bounds = index == 0 ? withSide : bounds.expandToInclude(withSide);
    }
    final scale = [
      1.0,
      size.width / bounds.width,
      size.height / bounds.height,
    ].reduce((a, b) => a < b ? a : b);
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-bounds.center.dx, -bounds.center.dy);

    final outline = Paint()..color = RetroPalette.outline;
    final face = Paint()..color = color;
    final dark = Paint()
      ..color = Color.from(
        alpha: color.a,
        red: color.r * 0.5,
        green: color.g * 0.5,
        blue: color.b * 0.5,
      );

    Rect cellAt(Offset center, double dy) => Rect.fromCenter(
      center: center.translate(0, dy),
      width: cellSize.width,
      height: cellSize.height,
    );

    if (stacked) {
      // Bottom to top, so each hex covers the one below it.
      for (final center in centers) {
        canvas
          ..drawPath(_hex(cellAt(center, side).inflate(_outline)), outline)
          ..drawPath(_hex(cellAt(center, side)), dark)
          ..drawPath(_hex(cellAt(center, 0).inflate(_outline)), outline)
          ..drawPath(_hex(cellAt(center, 0)), face);
      }
    } else {
      // One shared outline around the whole block, then sides, then faces.
      for (final center in centers) {
        canvas
          ..drawPath(_hex(cellAt(center, 0).inflate(_outline)), outline)
          ..drawPath(_hex(cellAt(center, side).inflate(_outline)), outline);
      }
      for (final center in centers) {
        canvas.drawPath(_hex(cellAt(center, side)), dark);
      }
      for (final center in centers) {
        canvas.drawPath(_hex(cellAt(center, 0)), face);
      }
    }
    canvas.restore();
  }

  /// A pointy-top hexagon filling [rect].
  static Path _hex(Rect rect) => Path()
    ..moveTo(rect.center.dx, rect.top)
    ..lineTo(rect.right, rect.top + rect.height * 0.25)
    ..lineTo(rect.right, rect.top + rect.height * 0.75)
    ..lineTo(rect.center.dx, rect.bottom)
    ..lineTo(rect.left, rect.top + rect.height * 0.75)
    ..lineTo(rect.left, rect.top + rect.height * 0.25)
    ..close();

  @override
  bool shouldRepaint(_FigurePainter old) =>
      old.color != color ||
      old.stacked != stacked ||
      old.centers.length != centers.length;
}
