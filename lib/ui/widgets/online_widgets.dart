import 'package:flutter/material.dart';

import '../theme/retro_palette.dart';
import 'pixel_icon.dart';

/// Shared building blocks of the online screens (account and leaderboard).

/// Screen header: back button, title pill with a colored left border and an
/// optional trailing square button.
class OnlineHeader extends StatelessWidget {
  const OnlineHeader({
    super.key,
    required this.title,
    required this.accent,
    required this.onBack,
    this.backTooltip,
    this.trailing,
  });

  final String title;
  final Color accent;
  final VoidCallback onBack;
  final String? backTooltip;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          OnlineSquareButton(
            key: const ValueKey('online-back-button'),
            tooltip:
                backTooltip ??
                MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: onBack,
            child: const PixelIcon(
              Icons.chevron_left_rounded,
              size: 18,
              color: RetroPalette.muted,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: RetroPalette.background,
                border: Border(
                  left: BorderSide(color: accent, width: 8),
                  top: _outline,
                  right: _outline,
                  bottom: _outline,
                ),
              ),
              child: Text(
                title.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: RetroPalette.fontFamily,
                  fontSize: 11,
                  color: RetroPalette.gold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          trailing ?? const SizedBox(width: 44),
        ],
      ),
    );
  }

  static const _outline = BorderSide(color: RetroPalette.outline, width: 3);
}

/// A 44x44 dark square button with a hard shadow.
class OnlineSquareButton extends StatelessWidget {
  const OnlineSquareButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.tooltip,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Opacity(
        opacity: onPressed == null ? 0.4 : 1,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: RetroPalette.panel,
            border: Border.fromBorderSide(
              BorderSide(color: RetroPalette.outline, width: 3),
            ),
            boxShadow: [
              BoxShadow(color: RetroPalette.shadow, offset: Offset(3, 3)),
            ],
          ),
          child: child,
        ),
      ),
    );
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: tooltip,
      child: tooltip == null
          ? button
          : Tooltip(message: tooltip, child: button),
    );
  }
}

/// A flat tab: colored when selected, dark panel otherwise.
class OnlineTab extends StatelessWidget {
  const OnlineTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.selectedColor = RetroPalette.panelLight,
    this.selectedTextColor = RetroPalette.gold,
    this.unselectedColor = RetroPalette.background,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  final Color selectedColor;
  final Color selectedTextColor;
  final Color unselectedColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? selectedColor : unselectedColor,
            border: const Border.fromBorderSide(
              BorderSide(color: RetroPalette.outline, width: 3),
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              fontFamily: RetroPalette.fontFamily,
              fontSize: 8,
              color: selected ? selectedTextColor : RetroPalette.muted,
            ),
          ),
        ),
      ),
    );
  }
}

/// A wide flat button with a 3 px border and a hard shadow.
///
/// The gold primary uses a dark gold shadow, like the artboards.
class OnlineWideButton extends StatelessWidget {
  const OnlineWideButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = RetroPalette.gold,
    this.textColor = RetroPalette.outline,
    this.borderColor = RetroPalette.outline,
    this.shadowColor = const Color(0xFF8A5F10),
    this.icon,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color textColor;
  final Color borderColor;
  final Color shadowColor;
  final Widget? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Opacity(
          opacity: enabled ? 1 : 0.55,
          child: Container(
            height: 52,
            margin: const EdgeInsets.only(right: 3, bottom: 3),
            decoration: BoxDecoration(
              color: color,
              border: Border.fromBorderSide(
                BorderSide(color: borderColor, width: 3),
              ),
              boxShadow: [
                BoxShadow(color: shadowColor, offset: const Offset(3, 3)),
              ],
            ),
            child: Center(
              child: busy
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: textColor,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[icon!, const SizedBox(width: 10)],
                        Text(
                          label,
                          style: TextStyle(
                            fontFamily: RetroPalette.fontFamily,
                            fontSize: 10,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A dark panel with a 3 px outline and a hard shadow.
class OnlinePanel extends StatelessWidget {
  const OnlinePanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.topAccent,
    this.borderColor = RetroPalette.outline,
    this.color = RetroPalette.background,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? topAccent;
  final Color borderColor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final side = BorderSide(color: borderColor, width: 3);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: Border(
          top: topAccent == null
              ? side
              : BorderSide(color: topAccent!, width: 6),
          left: side,
          right: side,
          bottom: side,
        ),
        boxShadow: const [
          BoxShadow(color: RetroPalette.shadow, offset: Offset(4, 4)),
        ],
      ),
      child: child,
    );
  }
}

/// Returns [color] at half brightness: the side of a chunky shape.
Color chunkySide(Color color) {
  final hsv = HSVColor.fromColor(color);
  return hsv.withValue(hsv.value * 0.5).toColor();
}

/// A chunky pointy-top hexagon: black outline, a darker side offset below
/// and a colored face, with [child] centered on the face.
class ChunkyHex extends StatelessWidget {
  const ChunkyHex({
    super.key,
    required this.width,
    required this.color,
    this.sideColor,
    this.child,
  });

  final double width;
  final Color color;
  final Color? sideColor;
  final Widget? child;

  double get _height => (width * 1.155).roundToDouble();
  double get _depth => width >= 80 ? 8 : 6;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: _height + _depth,
      child: CustomPaint(
        painter: _ChunkyHexPainter(
          face: color,
          side: sideColor ?? chunkySide(color),
          faceHeight: _height,
          depth: _depth,
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: width,
            height: _height,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _ChunkyHexPainter extends CustomPainter {
  const _ChunkyHexPainter({
    required this.face,
    required this.side,
    required this.faceHeight,
    required this.depth,
  });

  final Color face;
  final Color side;
  final double faceHeight;
  final double depth;

  static const _border = 3.0;

  Path _hex(Rect r) => Path()
    ..moveTo(r.center.dx, r.top)
    ..lineTo(r.right, r.top + r.height * 0.25)
    ..lineTo(r.right, r.top + r.height * 0.75)
    ..lineTo(r.center.dx, r.bottom)
    ..lineTo(r.left, r.top + r.height * 0.75)
    ..lineTo(r.left, r.top + r.height * 0.25)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Rect.fromLTWH(0, 0, size.width, faceHeight);
    final lowered = outer.translate(0, depth);
    final outline = Paint()..color = RetroPalette.outline;
    canvas
      ..drawPath(_hex(lowered), outline)
      ..drawPath(_hex(lowered.deflate(_border)), Paint()..color = side)
      ..drawPath(_hex(outer), outline)
      ..drawPath(_hex(outer.deflate(_border)), Paint()..color = face);
  }

  @override
  bool shouldRepaint(_ChunkyHexPainter old) =>
      old.face != face ||
      old.side != side ||
      old.faceHeight != faceHeight ||
      old.depth != depth;
}
