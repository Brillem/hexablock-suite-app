import 'package:flutter/widgets.dart';

/// The pixel glyphs of the game screens that the shared icon set lacks.
enum GameGlyph {
  pause([
    '........',
    '.##..##.',
    '.##..##.',
    '.##..##.',
    '.##..##.',
    '.##..##.',
    '.##..##.',
    '........',
  ]),
  play([
    '.#......',
    '.##.....',
    '.###....',
    '.####...',
    '.####...',
    '.###....',
    '.##.....',
    '.#......',
  ]),
  help([
    '..####..',
    '.##..##.',
    '.....##.',
    '....##..',
    '...##...',
    '...##...',
    '........',
    '...##...',
  ]),
  quit([
    '####....',
    '#.......',
    '#....#..',
    '#.######',
    '#....#..',
    '#.......',
    '####....',
    '........',
  ]);

  const GameGlyph(this.rows);

  /// Eight rows of eight cells; `#` is a lit pixel.
  final List<String> rows;
}

/// Draws a [GameGlyph] in whole logical pixels, like the shared pixel icons.
class GameGlyphIcon extends StatelessWidget {
  const GameGlyphIcon(this.glyph, {super.key, this.size = 18, this.color});

  final GameGlyph glyph;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint =
        color ?? IconTheme.of(context).color ?? const Color(0xFFFFFFFF);
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _GlyphPainter(glyph, tint)),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color);

  final GameGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = (size.width / 8).floorToDouble().clamp(1.0, double.infinity);
    final origin = Offset(
      (size.width - cell * 8) / 2,
      (size.height - cell * 8) / 2,
    );
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (var y = 0; y < glyph.rows.length; y++) {
      for (var x = 0; x < 8; x++) {
        if (glyph.rows[y][x] != '#') continue;
        canvas.drawRect(
          Rect.fromLTWH(origin.dx + x * cell, origin.dy + y * cell, cell, cell),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.color != color;
}
