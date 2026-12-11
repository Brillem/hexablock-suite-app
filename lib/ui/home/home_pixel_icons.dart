import 'package:flutter/material.dart';

/// A 16x16 pixel bitmap icon drawn with crisp, unblended squares.
class PixelBitmapIcon extends StatelessWidget {
  const PixelBitmapIcon(
    this.rows, {
    super.key,
    this.size = 22,
    required this.color,
    this.label,
  });

  /// One string per row; `#` marks a filled pixel.
  final List<String> rows;
  final double size;
  final Color color;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _BitmapPainter(rows, color)),
      ),
    );
  }
}

/// The Home header icons, traced from the design's 16x16 pixel art.
abstract final class HomePixelIcons {
  static const person = [
    '................',
    '.....######.....',
    '....########....',
    '....########....',
    '....########....',
    '....########....',
    '....########....',
    '.....######.....',
    '................',
    '................',
    '...##########...',
    '..############..',
    '..############..',
    '..############..',
    '..############..',
    '................',
  ];

  static const trophy = [
    '................',
    '....########....',
    '.##############.',
    '.#.##########.#.',
    '.#.##########.#.',
    '.##############.',
    '..############..',
    '...##########...',
    '.....######.....',
    '......####......',
    '......####......',
    '....########....',
    '...##########...',
    '...##########...',
    '...##########...',
    '................',
  ];

  static const globe = [
    '................',
    '.....######.....',
    '...##.#..#.##...',
    '..#..#....#..#..',
    '.#...#....#...#.',
    '.#..#......#..#.',
    '#...#......#...#',
    '################',
    '#...#......#...#',
    '.#..#......#..#.',
    '.#...#....#...#.',
    '..#..#....#..#..',
    '...##.#..#.##...',
    '.....######.....',
    '................',
    '................',
  ];
}

class _BitmapPainter extends CustomPainter {
  const _BitmapPainter(this.rows, this.color);

  final List<String> rows;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final columns = rows.first.length;
    final cell = size.width / columns;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < columns; x++) {
        if (rows[y][x] != '#') continue;
        // A hair of overlap avoids seams between fractional cells.
        canvas.drawRect(
          Rect.fromLTWH(x * cell, y * cell, cell + 0.2, cell + 0.2),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BitmapPainter old) =>
      old.rows != rows || old.color != color;
}
