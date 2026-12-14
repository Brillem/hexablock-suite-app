import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

import '../theme/retro_palette.dart';

/// Green felt with a low-contrast 2x2 checker dither.
class FeltBackground extends StatelessWidget {
  const FeltBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    // The felt and the content sit on separate layers: an animation in the
    // content does not paint the felt again, which on the web is costly.
    final content = child;
    return RepaintBoundary(
      child: CustomPaint(
        painter: const _FeltPainter(),
        child: content == null ? null : RepaintBoundary(child: content),
      ),
    );
  }
}

class _FeltPainter extends CustomPainter {
  const _FeltPainter();

  static const _step = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = RetroPalette.felt);
    // Each dither dot is a 2x2 square: one square-capped point of width 2
    // centered on it, all drawn in a single call.
    final dots = <double>[];
    for (var y = 0.0, row = 0; y < size.height; y += _step, row++) {
      for (var x = (row.isEven ? 0.0 : _step); x < size.width; x += _step * 2) {
        dots
          ..add(x + 1)
          ..add(y + 1);
      }
    }
    canvas.drawRawPoints(
      PointMode.points,
      Float32List.fromList(dots),
      Paint()
        ..color = RetroPalette.feltDark.withValues(alpha: 0.55)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.square,
    );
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
