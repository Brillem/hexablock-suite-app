import 'package:flutter/material.dart';

import '../theme/retro_palette.dart';

/// A pixel button: pressing it shifts it down by the shadow offset.
class PixelButton extends StatefulWidget {
  const PixelButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.color = RetroPalette.gold,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  });

  final Widget child;
  final VoidCallback? onPressed;
  final Color color;
  final EdgeInsetsGeometry padding;

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final offset = _pressed && enabled ? RetroPalette.shadowOffset : 0.0;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onPressed,
      child: Padding(
        padding: const EdgeInsets.only(
          right: RetroPalette.shadowOffset,
          bottom: RetroPalette.shadowOffset,
        ),
        child: Transform.translate(
          offset: Offset(offset, offset),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: enabled ? widget.color : RetroPalette.panel,
              border: Border.all(
                color: RetroPalette.outline,
                width: RetroPalette.outlineWidth,
              ),
              boxShadow: [
                if (offset == 0)
                  const BoxShadow(
                    color: RetroPalette.shadow,
                    offset: Offset(
                      RetroPalette.shadowOffset,
                      RetroPalette.shadowOffset,
                    ),
                  ),
              ],
            ),
            child: Padding(
              padding: widget.padding,
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  fontFamily: RetroPalette.fontFamily,
                  fontSize: 10,
                  color: enabled ? RetroPalette.outline : RetroPalette.muted,
                ),
                child: Center(widthFactor: 1, child: widget.child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
