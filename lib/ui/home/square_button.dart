import 'package:flutter/material.dart';

import '../theme/retro_palette.dart';

/// A 44 px high header button with a thick outline and a hard shadow.
class SquareButton extends StatelessWidget {
  const SquareButton({
    super.key,
    required this.child,
    required this.tooltip,
    required this.onPressed,
    this.width = 44,
  });

  final Widget child;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Null lets the button grow with its child.
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: Container(
            width: width,
            height: 44,
            decoration: BoxDecoration(
              color: RetroPalette.panel,
              border: Border.all(color: RetroPalette.outline, width: 3),
              boxShadow: const [
                BoxShadow(color: RetroPalette.shadow, offset: Offset(3, 3)),
              ],
            ),
            child: Center(widthFactor: 1, child: child),
          ),
        ),
      ),
    );
  }
}
