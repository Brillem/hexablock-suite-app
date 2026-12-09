import 'package:flutter/material.dart';

import '../theme/retro_palette.dart';

/// Green felt with a low-contrast 2x2 checker dither.
class FeltBackground extends StatelessWidget {
  const FeltBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: const _FeltPainter(), child: child);
  }
}

class _FeltPainter extends CustomPainter {
  const _FeltPainter();

  static const _step = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = RetroPalette.felt);
    final dark = Paint()..color = RetroPalette.feltDark.withValues(alpha: 0.55);
    for (var y = 0.0, row = 0; y < size.height; y += _step, row++) {
      for (var x = (row.isEven ? 0.0 : _step); x < size.width; x += _step * 2) {
        canvas.drawRect(Rect.fromLTWH(x, y, 2, 2), dark);
      }
    }
    // A soft lit area in the middle, like a lamp over the table.
    final center = size.center(Offset.zero);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                RetroPalette.feltLight.withValues(alpha: 0.35),
                RetroPalette.feltLight.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: center, radius: size.longestSide * 0.6),
            ),
    );
  }

  @override
  bool shouldRepaint(_FeltPainter oldDelegate) => false;
}
