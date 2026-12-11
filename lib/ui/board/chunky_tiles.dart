import 'dart:math' as math;
import 'dart:ui';

import 'hex_layout.dart';

/// The "chunky" tile finish shared by every board and tray piece.
///
/// A filled tile is a black outline around a colored face, with a darker
/// side (the face at half brightness) showing below it, like a casino chip.
/// Empty board cells are flat: an outline and a dark face, no side.
abstract final class ChunkyTiles {
  static const outline = Color(0xFF0A0612);
  static const emptyFace = Color(0xFF0B2A21);

  /// The side color of a tile: its [face] at 50% brightness.
  static Color sideOf(Color face) => Color.from(
    alpha: face.a,
    red: face.r / 2,
    green: face.g / 2,
    blue: face.b / 2,
  );

  /// The outline thickness, in whole pixels, for a hex of [radius].
  static double outlineWidth(double radius) =>
      radius < 10 ? 1 : (radius * 0.09).roundToDouble().clamp(2, 3);

  /// How far the side shows below the face, in whole pixels.
  static double sideDepth(double radius) =>
      (radius * 0.3).roundToDouble().clamp(2, 6);

  /// A flat empty board cell: outline and dark face.
  static void paintEmpty(Canvas canvas, Offset c, double radius) {
    final o = outlineWidth(radius);
    canvas
      ..drawPath(HexLayout.hexPath(c, radius), Paint()..color = outline)
      ..drawPath(HexLayout.hexPath(c, radius - o), Paint()..color = emptyFace);
  }

  /// One chip-like tile whose outline reaches [radius].
  static void paintTile(Canvas canvas, Offset c, double radius, Color face) {
    final o = outlineWidth(radius);
    final side = Offset(0, sideDepth(radius));
    canvas
      ..drawPath(HexLayout.hexPath(c + side, radius), Paint()..color = outline)
      ..drawPath(
        HexLayout.hexPath(c + side, radius - o),
        Paint()..color = sideOf(face),
      )
      ..drawPath(HexLayout.hexPath(c, radius), Paint()..color = outline)
      ..drawPath(HexLayout.hexPath(c, radius - o), Paint()..color = face);
  }

  /// Several touching cells drawn as one block: a single outline around
  /// their union, no inner lines, and one side below. [radius] is the
  /// spacing radius of the cells, so their faces tile without seams.
  static void paintBlock(
    Canvas canvas,
    List<Offset> centers,
    double radius,
    Color face,
  ) {
    if (centers.isEmpty) return;
    final o = outlineWidth(radius);
    final side = Offset(0, sideDepth(radius));
    final outlinePaint = Paint()..color = outline;
    for (final c in centers) {
      canvas.drawPath(HexLayout.hexPath(c + side, radius + o), outlinePaint);
    }
    canvas.drawPath(
      _union([for (final c in centers) c + side], radius),
      Paint()..color = sideOf(face),
    );
    for (final c in centers) {
      canvas.drawPath(HexLayout.hexPath(c, radius + o), outlinePaint);
    }
    canvas.drawPath(_union(centers, radius), Paint()..color = face);
  }

  /// The union of hexes of [radius] at [centers], as one path.
  static Path _union(List<Offset> centers, double radius) {
    var path = HexLayout.hexPath(centers.first, radius);
    for (final c in centers.skip(1)) {
      path = Path.combine(
        PathOperation.union,
        path,
        HexLayout.hexPath(c, radius),
      );
    }
    return path;
  }

  /// The vertical step between chips of a stack of [count] on a cell of
  /// [radius]; tall stacks are compressed so they never climb past one cell.
  static double chipStep(double radius, int count) {
    if (count <= 1) return 0;
    final rise = math.min(radius, (count - 1) * radius * 0.32);
    return rise / (count - 1);
  }
}
