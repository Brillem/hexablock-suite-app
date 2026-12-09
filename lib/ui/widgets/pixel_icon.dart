import 'package:flutter/material.dart';

/// A drop-in replacement for [Icon] that draws 8x8 pixel bitmaps.
///
/// Icons without a bitmap fall back to the regular Material glyph.
class PixelIcon extends StatelessWidget {
  const PixelIcon(this.icon, {super.key, this.size, this.color, this.label});

  final IconData icon;
  final double? size;
  final Color? color;
  final String? label;

  static const _star = [
    '...##...',
    '...##...',
    '.######.',
    '########',
    '.######.',
    '..####..',
    '.##..##.',
    '.#....#.',
  ];
  static const _starOutline = [
    '...##...',
    '...##...',
    '.######.',
    '##....##',
    '.#....#.',
    '..#..#..',
    '.##..##.',
    '.#....#.',
  ];
  static const _flame = [
    '...#....',
    '..##..#.',
    '..###.##',
    '.#######',
    '.#######',
    '.#######',
    '..#####.',
    '...###..',
  ];
  static const _tap = [
    '...##...',
    '...##...',
    '...##...',
    '...####.',
    '.#######',
    '########',
    '.#######',
    '..#####.',
  ];
  static const _flag = [
    '#####...',
    '######..',
    '#####...',
    '#.......',
    '#.......',
    '#.......',
    '#.......',
    '#.......',
  ];
  static const _puzzle = [
    '...##...',
    '..####..',
    '...##...',
    '########',
    '########',
    '########',
    '########',
    '########',
  ];
  static const _swipe = [
    '........',
    '..#..#..',
    '.#....#.',
    '########',
    '.#....#.',
    '..#..#..',
    '........',
    '........',
  ];
  static const _undo = [
    '..#.....',
    '.#####..',
    '##...##.',
    '.#....#.',
    '......#.',
    '.....##.',
    '..####..',
    '........',
  ];
  static const _refresh = [
    '..####..',
    '.#....#.',
    '#....###',
    '#.....#.',
    '#.......',
    '#.......',
    '.#....#.',
    '..####..',
  ];
  static const _volumeOn = [
    '...#..#.',
    '..##.#.#',
    '####.#.#',
    '####.#.#',
    '####.#.#',
    '..##.#.#',
    '...#..#.',
    '........',
  ];
  static const _volumeOff = [
    '...#....',
    '..##....',
    '####.#.#',
    '####..#.',
    '####..#.',
    '..##.#.#',
    '...#....',
    '........',
  ];
  static const _lock = [
    '..####..',
    '.#....#.',
    '.#....#.',
    '########',
    '########',
    '###..###',
    '########',
    '########',
  ];
  static const _check = [
    '.......#',
    '......##',
    '#....##.',
    '##..##..',
    '.####...',
    '..##....',
    '........',
    '........',
  ];
  static const _chevron = [
    '..##....',
    '...##...',
    '....##..',
    '.....##.',
    '....##..',
    '...##...',
    '..##....',
    '........',
  ];
  static const _arrow = [
    '....#...',
    '.....#..',
    '......#.',
    '########',
    '......#.',
    '.....#..',
    '....#...',
    '........',
  ];

  /// Bitmaps by Material icon; `mirror` flips the bitmap horizontally.
  static final Map<IconData, ({List<String> rows, bool mirror})> _bitmaps = {
    Icons.star_rounded: (rows: _star, mirror: false),
    Icons.star_outline_rounded: (rows: _starOutline, mirror: false),
    Icons.local_fire_department_rounded: (rows: _flame, mirror: false),
    Icons.touch_app: (rows: _tap, mirror: false),
    Icons.flag_rounded: (rows: _flag, mirror: false),
    Icons.extension_rounded: (rows: _puzzle, mirror: false),
    Icons.swipe_rounded: (rows: _swipe, mirror: false),
    Icons.undo_rounded: (rows: _undo, mirror: false),
    Icons.redo_rounded: (rows: _undo, mirror: true),
    Icons.rotate_left_rounded: (rows: _undo, mirror: false),
    Icons.rotate_right_rounded: (rows: _undo, mirror: true),
    Icons.refresh_rounded: (rows: _refresh, mirror: false),
    Icons.volume_up_rounded: (rows: _volumeOn, mirror: false),
    Icons.volume_off_rounded: (rows: _volumeOff, mirror: false),
    Icons.lock_rounded: (rows: _lock, mirror: false),
    Icons.check_rounded: (rows: _check, mirror: false),
    Icons.chevron_right_rounded: (rows: _chevron, mirror: false),
    Icons.chevron_left_rounded: (rows: _chevron, mirror: true),
    Icons.arrow_forward_rounded: (rows: _arrow, mirror: false),
  };

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final bitmap = _bitmaps[icon];
    final dimension = size ?? theme.size ?? 24;
    final tint = color ?? theme.color ?? Colors.white;
    if (bitmap == null) {
      return Icon(icon, size: dimension, color: tint, semanticLabel: label);
    }
    return Semantics(
      label: label,
      child: SizedBox.square(
        dimension: dimension,
        child: CustomPaint(
          painter: _PixelIconPainter(bitmap.rows, bitmap.mirror, tint),
        ),
      ),
    );
  }
}

class _PixelIconPainter extends CustomPainter {
  const _PixelIconPainter(this.rows, this.mirror, this.color);

  final List<String> rows;
  final bool mirror;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Whole logical pixels per bitmap cell, centered in the box.
    final cell = (size.width / 8).floorToDouble().clamp(1.0, double.infinity);
    final origin = Offset(
      (size.width - cell * 8) / 2,
      (size.height - cell * 8) / 2,
    );
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < 8; x++) {
        if (rows[y][mirror ? 7 - x : x] != '#') continue;
        canvas.drawRect(
          Rect.fromLTWH(origin.dx + x * cell, origin.dy + y * cell, cell, cell),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PixelIconPainter old) =>
      old.rows != rows || old.mirror != mirror || old.color != color;
}
