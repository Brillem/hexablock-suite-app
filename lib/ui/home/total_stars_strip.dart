import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/retro_palette.dart';
import '../widgets/pixel_icon.dart';

/// The stars earned across every game that rates its levels.
class TotalStarsStrip extends StatelessWidget {
  const TotalStarsStrip({super.key, required this.stars, required this.max});

  final int stars;
  final int max;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: RetroPalette.background,
        border: Border.all(color: RetroPalette.outline, width: 3),
        boxShadow: const [
          BoxShadow(color: RetroPalette.shadow, offset: Offset(3, 3)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.homeTotal,
            style: const TextStyle(
              fontFamily: RetroPalette.fontFamily,
              fontSize: 9,
              color: RetroPalette.muted,
            ),
          ),
          const SizedBox(width: 10),
          const PixelIcon(
            Icons.star_rounded,
            size: 16,
            color: RetroPalette.gold,
          ),
          const SizedBox(width: 6),
          Text(
            '$stars / $max',
            style: const TextStyle(
              fontFamily: RetroPalette.fontFamily,
              fontSize: 11,
              color: RetroPalette.gold,
            ),
          ),
        ],
      ),
    );
  }
}
