import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../home/game_summary.dart';
import '../theme/retro_palette.dart';
import '../widgets/pixel_icon.dart';

/// The mode's title with its stars and cleared levels.
class ModeBanner extends StatelessWidget {
  const ModeBanner({
    super.key,
    required this.title,
    required this.accent,
    required this.summary,
  });

  final String title;
  final Color accent;
  final LevelsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: RetroPalette.background,
        border: Border.all(color: RetroPalette.outline, width: 3),
        boxShadow: const [
          BoxShadow(color: RetroPalette.shadow, offset: Offset(5, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 8, color: accent),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontFamily: RetroPalette.fontFamily,
                          fontSize: 18,
                          color: RetroPalette.gold,
                          shadows: [
                            Shadow(
                              color: RetroPalette.outline,
                              offset: Offset(2, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (summary.rated) ...[
                      const PixelIcon(
                        Icons.star_rounded,
                        size: 16,
                        color: RetroPalette.gold,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${summary.stars}/${summary.maxStars}',
                        style: const TextStyle(
                          fontFamily: RetroPalette.fontFamily,
                          fontSize: 11,
                          color: RetroPalette.gold,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 10,
                        padding: const EdgeInsets.all(2),
                        color: RetroPalette.outline,
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: summary.total == 0
                              ? 0
                              : summary.cleared / summary.total,
                          heightFactor: 1,
                          child: ColoredBox(color: accent),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      l10n.levelSelectCleared(summary.cleared, summary.total),
                      style: const TextStyle(
                        fontFamily: RetroPalette.fontFamily,
                        fontSize: 8,
                        color: RetroPalette.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
