import 'dart:typed_data';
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

  /// One chip-like tile that fills the cell of [radius]: the face sits on
  /// top and its side shows below, both inside the cell's height. The face
  /// keeps the full cell width and is flattened by the side depth, like a
  /// chip seen from above at an angle.
  static void paintTile(Canvas canvas, Offset c, double radius, Color face) {
    final o = outlineWidth(radius);
    final depth = sideDepth(radius);
    final squash = (radius - depth / 2) / radius;
    final top = c - Offset(0, depth / 2);
    final bottom = c + Offset(0, depth / 2);
    canvas
      ..drawPath(_flatHex(bottom, radius, squash), Paint()..color = outline)
      ..drawPath(
        _flatHex(bottom, radius - o, squash),
        Paint()..color = sideOf(face),
      )
      ..drawPath(_flatHex(top, radius, squash), Paint()..color = outline)
      ..drawPath(_flatHex(top, radius - o, squash), Paint()..color = face);
  }

  /// A hex of [radius] at [c], its height scaled by [squash].
  static Path _flatHex(Offset c, double radius, double squash) =>
      HexLayout.hexPath(Offset.zero, radius)
          .transform(
            Float64List.fromList([
              1, 0, 0, 0, //
              0, squash, 0, 0,
              0, 0, 1, 0,
              0, 0, 0, 1,
            ]),
          )
          .shift(c);

  /// The vertical step between chips of a stack of [count] on a cell of
  /// [radius]: about one side depth, so each chip reads as a thin layer.
  /// It is the same for every stack; a full stack of ten rises 1.62 radius.
  static double chipStep(double radius, int count) =>
      count <= 1 ? 0 : radius * 0.18;
}
