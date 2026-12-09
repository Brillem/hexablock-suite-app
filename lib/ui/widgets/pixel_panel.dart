import 'package:flutter/material.dart';

import '../theme/retro_palette.dart';

/// A square panel with a 2 px outline and a hard drop shadow.
class PixelPanel extends StatelessWidget {
  const PixelPanel({
    super.key,
    required this.child,
    this.color = RetroPalette.panel,
    this.accent,
    this.padding = const EdgeInsets.all(12),
    this.shadowOffset = RetroPalette.shadowOffset,
  });

  final Widget child;
  final Color color;

  /// When set, draws a thick accent strip on the top edge.
  final Color? accent;
  final EdgeInsetsGeometry padding;
  final double shadowOffset;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        border: Border.all(
          color: RetroPalette.outline,
          width: RetroPalette.outlineWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: RetroPalette.shadow,
            offset: Offset(shadowOffset, shadowOffset),
          ),
        ],
      ),
      // Without an accent the child keeps the incoming constraints, so it can
      // fill a tight grid cell.
      child: accent == null
          ? Padding(padding: padding, child: child)
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(height: 4, color: accent),
                Padding(padding: padding, child: child),
              ],
            ),
    );
  }
}
