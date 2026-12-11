import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/retro_palette.dart';

/// The casino sign with two rows of alternating red and gold lights.
class MarqueeHeader extends StatelessWidget {
  const MarqueeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: RetroPalette.background,
        border: Border.all(color: RetroPalette.outline, width: 3),
        boxShadow: const [
          BoxShadow(color: RetroPalette.shadow, offset: Offset(5, 5)),
        ],
      ),
      child: Column(
        children: [
          const _Lights(first: RetroPalette.red, second: RetroPalette.gold),
          const SizedBox(height: 14),
          Text(
            l10n.homeMarqueeTitle,
            style: const TextStyle(
              fontFamily: RetroPalette.fontFamily,
              fontSize: 32,
              letterSpacing: 2,
              color: RetroPalette.gold,
              shadows: [
                // Painted first to last: the far shadow stays behind.
                Shadow(color: RetroPalette.outline, offset: Offset(6, 6)),
                Shadow(color: RetroPalette.red, offset: Offset(3, 3)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.homeMarqueeSubtitle,
            style: const TextStyle(
              fontFamily: RetroPalette.fontFamily,
              fontSize: 15,
              color: RetroPalette.cream,
              shadows: [
                Shadow(color: RetroPalette.outline, offset: Offset(2, 2)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const _Lights(first: RetroPalette.gold, second: RetroPalette.red),
        ],
      ),
    );
  }
}

class _Lights extends StatelessWidget {
  const _Lights({required this.first, required this.second});

  final Color first;
  final Color second;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 14; i++) ...[
              if (i > 0) const SizedBox(width: 9),
              ColoredBox(
                color: i.isEven ? first : second,
                child: const SizedBox.square(dimension: 8),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
