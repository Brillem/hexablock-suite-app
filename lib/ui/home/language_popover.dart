import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../audio/sfx.dart';
import '../audio/sfx_scope.dart';
import '../locale_scope.dart';
import '../theme/retro_palette.dart';

const _width = 250.0;
const _screenMargin = 16.0;

/// Opens the language menu under the widget of [anchorContext], over a dimmed
/// screen. Tapping outside closes it.
Future<void> showLanguagePopover(BuildContext anchorContext) {
  final button = anchorContext.findRenderObject()! as RenderBox;
  final navigator = Navigator.of(anchorContext);
  final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
  final anchor =
      button.localToGlobal(Offset.zero, ancestor: overlay) & button.size;
  final right = (overlay.size.width - anchor.right).clamp(
    _screenMargin,
    double.infinity,
  );

  return showGeneralDialog<void>(
    context: anchorContext,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(anchorContext)
        .modalBarrierDismissLabel,
    barrierColor: const Color(0x9905030A),
    transitionDuration: const Duration(milliseconds: 120),
    pageBuilder: (context, _, _) => Stack(
      children: [
        Positioned(
          top: anchor.bottom + 3,
          right: overlay.size.width - anchor.center.dx - 10,
          child: const CustomPaint(
            size: Size(20, 12),
            painter: _ArrowPainter(),
          ),
        ),
        Positioned(
          top: anchor.bottom + 14,
          right: right,
          width: _width,
          child: const _LanguagePanel(),
        ),
      ],
    ),
  );
}

class _LanguagePanel extends StatelessWidget {
  const _LanguagePanel();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = LocaleScope.of(context);
    final device = View.of(context).platformDispatcher.locale;
    // Unsupported device languages fall back to English.
    final detected = device.languageCode == 'es'
        ? l10n.languageSpanish
        : l10n.languageEnglish;
    final options = <(String, Locale?, String, String)>[
      (
        'device',
        null,
        l10n.languageOptionDevice,
        l10n.languageDeviceDetected(detected),
      ),
      (
        'en',
        const Locale('en'),
        l10n.languageOptionEnglish,
        l10n.languageEnglishName,
      ),
      (
        'es',
        const Locale('es'),
        l10n.languageOptionSpanish,
        l10n.languageSpanishName,
      ),
    ];

    return Material(
      type: MaterialType.transparency,
      child: Container(
        key: const ValueKey('language-popover'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: RetroPalette.panel,
          border: Border.all(color: RetroPalette.outline, width: 3),
          boxShadow: const [
            BoxShadow(color: Color(0xB3000000), offset: Offset(5, 5)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.languageMenuTitle, style: _text(9, RetroPalette.muted)),
            for (final (id, value, label, detail) in options) ...[
              const SizedBox(height: 10),
              _LanguageOption(
                key: ValueKey('language-option-$id'),
                label: label,
                detail: detail,
                selected: locale.value?.languageCode == value?.languageCode,
                onTap: () {
                  SfxScope.of(context).play(Sfx.tap);
                  locale.value = value;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    super.key,
    required this.label,
    required this.detail,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: RetroPalette.background,
            border: Border.all(
              color: selected ? RetroPalette.gold : RetroPalette.outline,
              width: 3,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: selected ? RetroPalette.gold : RetroPalette.background,
                  border: Border.all(color: RetroPalette.outline, width: 3),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: _text(10, RetroPalette.cream)),
                    const SizedBox(height: 6),
                    Text(detail, style: _text(7, RetroPalette.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

TextStyle _text(double size, Color color) => TextStyle(
  fontFamily: RetroPalette.fontFamily,
  fontSize: size,
  color: color,
);

/// The small triangle pointing at the button.
class _ArrowPainter extends CustomPainter {
  const _ArrowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(size.width / 2, 0)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()..color = RetroPalette.outline,
    );
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) => false;
}
