import 'package:flutter/material.dart';

/// Scanlines every 3 px and a soft vignette over [child]; ignores touches.
class CrtOverlay extends StatelessWidget {
  const CrtOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        const Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(child: CustomPaint(painter: _CrtPainter())),
          ),
        ),
      ],
    );
  }
}

class _CrtPainter extends CustomPainter {
  const _CrtPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()..color = const Color(0x0F000000);
    for (var y = 0.0; y < size.height; y += 3) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), line);
    }
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          radius: 0.9,
          colors: const [Color(0x00000000), Color(0x59000000)],
          stops: const [0.65, 1],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_CrtPainter oldDelegate) => false;
}
