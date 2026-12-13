import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../theme/retro_palette.dart';
import '../widgets/pixel_icon.dart';
import 'game_summary.dart';

/// One game on the Home grid: colored band with a figure, title, tagline,
/// stat row and a progress bar pinned to the bottom.
class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.title,
    required this.tagline,
    required this.color,
    required this.figure,
    required this.summary,
    required this.onTap,
  });

  final String title;
  final String tagline;
  final Color color;
  final Widget figure;

  /// Null while progress loads or when it cannot be read.
  final GameSummary? summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = this.summary;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: RetroPalette.panel,
            border: Border.all(color: RetroPalette.outline, width: 3),
            boxShadow: const [
              BoxShadow(color: RetroPalette.shadow, offset: Offset(4, 4)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 92,
                decoration: BoxDecoration(
                  color: color,
                  border: const Border(
                    bottom: BorderSide(color: RetroPalette.outline, width: 3),
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ExcludeSemantics(child: figure),
                    if (summary != null && summary.neverPlayed)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: _NewTag(label: l10n.homeNewTag),
                      ),
                  ],
                ),
              ),
              // Fills the card, so stat rows and bars line up across a row.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(title, style: _text(12, RetroPalette.gold)),
                      const SizedBox(height: 9),
                      SizedBox(
                        height: 10,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            tagline,
                            style: _text(7, RetroPalette.muted),
                          ),
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(height: 9),
                      SizedBox(height: 14, child: _StatRow(summary: summary)),
                      const SizedBox(height: 9),
                      _ProgressBar(value: summary?.progress ?? 0, color: color),
                    ],
                  ),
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
  height: 1,
  color: color,
);

class _NewTag extends StatelessWidget {
  const _NewTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      decoration: BoxDecoration(
        color: RetroPalette.red,
        border: Border.all(color: RetroPalette.outline, width: 2),
      ),
      child: Text(label, style: _text(7, RetroPalette.cream)),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.summary});

  final GameSummary? summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final (label, value, star) = switch (summary) {
      ScoreSummary(:final bestTile?) => (
        l10n.homeStatBestTile,
        number.format(bestTile),
        false,
      ),
      ScoreSummary(:final best) => (
        l10n.homeStatBest,
        best == null ? '-' : number.format(best),
        false,
      ),
      LevelsSummary(rated: true, :final stars, :final maxStars) => (
        l10n.homeStatStars,
        '$stars/$maxStars',
        true,
      ),
      LevelsSummary(:final cleared, :final total) => (
        l10n.homeStatCleared,
        '$cleared/$total',
        false,
      ),
      null => ('', '', false),
    };
    return Row(
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(label, style: _text(7, RetroPalette.muted)),
          ),
        ),
        const SizedBox(width: 4),
        if (star) ...[
          const PixelIcon(
            Icons.star_rounded,
            size: 8,
            color: RetroPalette.cream,
          ),
          const SizedBox(width: 3),
        ],
        Text(value, style: _text(10, RetroPalette.cream)),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 8,
      padding: const EdgeInsets.all(2),
      color: RetroPalette.outline,
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: value,
        heightFactor: 1,
        child: ColoredBox(color: color),
      ),
    );
  }
}
