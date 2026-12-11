import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/retro_palette.dart';
import '../widgets/pixel_icon.dart';
import 'game_dialogs.dart';
import 'game_hud.dart';

/// The headline block of an end panel: a small caption over a big title.
class _EndBanner extends StatelessWidget {
  const _EndBanner({
    required this.caption,
    required this.title,
    required this.color,
    required this.inset,
    required this.textColor,
    required this.titleShadow,
  });

  final String caption;
  final String title;
  final Color color;
  final Color inset;
  final Color textColor;
  final Color titleShadow;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: RetroPalette.outline, width: 3),
      ),
      child: Column(
        children: [
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              caption.toUpperCase(),
              style: TextStyle(
                fontFamily: RetroPalette.fontFamily,
                fontSize: 8,
                color: textColor,
              ),
            ),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: TextStyle(
                fontFamily: RetroPalette.fontFamily,
                fontSize: 32,
                color: textColor,
                shadows: [
                  Shadow(color: titleShadow, offset: const Offset(3, 3)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // The darker inset band along the bottom edge.
          Container(height: 6, color: inset),
        ],
      ),
    );
  }
}

/// The final score with its optional NEW BEST tag.
class _ScoreBlock extends StatelessWidget {
  const _ScoreBlock({
    required this.label,
    required this.score,
    required this.newBest,
    required this.tagColor,
    required this.tagText,
  });

  final String label;
  final int score;
  final bool newBest;
  final Color tagColor;
  final Color tagText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: RetroPalette.fontFamily,
            fontSize: 8,
            color: RetroPalette.muted,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          formatScore(score),
          key: const ValueKey('end-score'),
          style: const TextStyle(
            fontFamily: RetroPalette.fontFamily,
            fontSize: 28,
            color: RetroPalette.gold,
            shadows: [
              Shadow(color: RetroPalette.outline, offset: Offset(3, 3)),
            ],
          ),
        ),
        if (newBest) ...[
          const SizedBox(height: 8),
          Container(
            key: const ValueKey('end-new-best'),
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
            decoration: BoxDecoration(
              color: tagColor,
              border: Border.all(color: RetroPalette.outline, width: 2),
            ),
            child: Text(
              l10n.endNewBest,
              style: TextStyle(
                fontFamily: RetroPalette.fontFamily,
                fontSize: 7,
                color: tagText,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Groups thousands with commas, as the artboards show scores ("1,480").
String formatScore(int score) {
  final digits = score.abs().toString();
  final buffer = StringBuffer(score < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// A pixel star; [lit] false draws it dimmed.
class PixelStar extends StatelessWidget {
  const PixelStar({super.key, required this.size, required this.lit});

  final double size;
  final bool lit;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _StarPainter(lit)),
  );
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.lit);

  final bool lit;

  // The 16×16 star of the artboard: an outline and its face.
  static const _outline = [
    '.......##.......',
    '.......##.......',
    '.......##.......',
    '......####......',
    '......####......',
    '.##############.',
    '.##############.',
    '...##########...',
    '...##########...',
    '....########....',
    '...##########...',
    '...####..####...',
    '..####....####..',
    '..###......###..',
    '..##........##..',
    '................',
  ];
  static const _face = [
    '................',
    '.......##.......',
    '.......##.......',
    '.......##.......',
    '......####......',
    '......####......',
    '..############..',
    '....########....',
    '....########....',
    '.....######.....',
    '....########....',
    '....###..###....',
    '...###....###...',
    '...##......##...',
    '................',
    '................',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 16;
    void draw(List<String> rows, Color color) {
      final paint = Paint()
        ..color = color
        ..isAntiAlias = false;
      for (var y = 0; y < 16; y++) {
        for (var x = 0; x < 16; x++) {
          if (rows[y][x] != '#') continue;
          canvas.drawRect(
            Rect.fromLTWH(x * cell, y * cell, cell + 0.5, cell + 0.5),
            paint,
          );
        }
      }
    }

    draw(_outline, RetroPalette.outline);
    draw(_face, lit ? RetroPalette.gold : RetroPalette.panelLight);
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.lit != lit;
}

/// Small two-column stats of an end panel, such as MOVES and TIME.
class _EndStats extends StatelessWidget {
  const _EndStats({required this.stats});

  final List<GameStat> stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: RetroPalette.background,
        border: Border.all(color: RetroPalette.outline, width: 3),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < stats.length; i++) ...[
              if (i > 0)
                const SizedBox(
                  width: 3,
                  child: ColoredBox(color: RetroPalette.outline),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Column(
                    children: [
                      Text(
                        stats[i].label.toUpperCase(),
                        style: const TextStyle(
                          fontFamily: RetroPalette.fontFamily,
                          fontSize: 7,
                          color: RetroPalette.muted,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        stats[i].value,
                        style: const TextStyle(
                          fontFamily: RetroPalette.fontFamily,
                          fontSize: 11,
                          color: RetroPalette.cream,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The victory panel: WIN!, stars, score, NEW BEST and the next steps.
class WinPanel extends StatelessWidget {
  const WinPanel({
    super.key,
    required this.caption,
    required this.score,
    required this.newBest,
    required this.stats,
    required this.backLabel,
    required this.onReplay,
    required this.onBack,
    this.stars,
    this.onNext,
  });

  /// The line above WIN!, e.g. "LEVEL 6" or the mode name.
  final String caption;
  final int score;
  final bool newBest;
  final List<GameStat> stats;

  /// Stars to show (0–3); null hides the row, as in modes without stars.
  final int? stars;
  final String backLabel;
  final VoidCallback? onNext;
  final VoidCallback onReplay;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stars = this.stars;
    return GameDialogPanel(
      key: const ValueKey('win-panel'),
      gap: 14,
      children: [
        const MarqueeLights(first: RetroPalette.red, second: RetroPalette.gold),
        _EndBanner(
          caption: caption,
          title: l10n.endWinTitle,
          color: RetroPalette.gold,
          inset: const Color(0xFFC98A12),
          textColor: RetroPalette.outline,
          titleShadow: RetroPalette.cream,
        ),
        if (stars != null)
          Semantics(
            label: l10n.endStars(stars),
            child: ExcludeSemantics(
              child: Row(
                key: const ValueKey('win-stars'),
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  PixelStar(size: 52, lit: stars >= 1),
                  const SizedBox(width: 10),
                  PixelStar(size: 64, lit: stars >= 2),
                  const SizedBox(width: 10),
                  PixelStar(size: 52, lit: stars >= 3),
                ],
              ),
            ),
          ),
        _ScoreBlock(
          label: l10n.summaryScore,
          score: score,
          newBest: newBest,
          tagColor: RetroPalette.red,
          tagText: RetroPalette.cream,
        ),
        if (stats.isNotEmpty) _EndStats(stats: stats),
        if (onNext != null)
          WideButton(
            key: const ValueKey('win-next'),
            label: l10n.nextLevel.toUpperCase(),
            onPressed: onNext,
            color: RetroPalette.mint,
            shadow: const Color(0xFF1E6B44),
          ),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                key: const ValueKey('win-replay'),
                label: l10n.endReplay,
                onPressed: onReplay,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SecondaryButton(
                key: const ValueKey('win-back'),
                label: backLabel,
                onPressed: onBack,
              ),
            ),
          ],
        ),
        const MarqueeLights(first: RetroPalette.gold, second: RetroPalette.red),
      ],
    );
  }
}

/// The defeat panel: BUST!, the reason, final score and how to go on.
class DefeatPanel extends StatelessWidget {
  const DefeatPanel({
    super.key,
    required this.caption,
    required this.reason,
    required this.score,
    required this.newBest,
    required this.stats,
    required this.backLabel,
    required this.onPlayAgain,
    required this.onBack,
  });

  final String caption;
  final String reason;
  final int score;
  final bool newBest;
  final List<GameStat> stats;
  final String backLabel;
  final VoidCallback onPlayAgain;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GameDialogPanel(
      key: const ValueKey('defeat-panel'),
      gap: 14,
      children: [
        const MarqueeLights(
          first: RetroPalette.red,
          second: RetroPalette.panelLight,
        ),
        _EndBanner(
          caption: caption,
          title: l10n.endBustTitle,
          color: RetroPalette.red,
          inset: const Color(0xFFA01E24),
          textColor: RetroPalette.cream,
          titleShadow: RetroPalette.outline,
        ),
        Text(
          reason,
          key: const ValueKey('defeat-reason'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: RetroPalette.fontFamily,
            fontSize: 8,
            height: 1.7,
            color: RetroPalette.muted,
          ),
        ),
        _ScoreBlock(
          label: l10n.endFinalScore,
          score: score,
          newBest: newBest,
          tagColor: RetroPalette.gold,
          tagText: RetroPalette.outline,
        ),
        if (stats.isNotEmpty) _EndStats(stats: stats),
        WideButton(
          key: const ValueKey('defeat-play-again'),
          label: l10n.actionPlayAgain.toUpperCase(),
          icon: const PixelIcon(Icons.refresh_rounded),
          onPressed: onPlayAgain,
        ),
        SecondaryButton(
          key: const ValueKey('defeat-back'),
          label: backLabel,
          onPressed: onBack,
        ),
        const MarqueeLights(
          first: RetroPalette.panelLight,
          second: RetroPalette.red,
        ),
      ],
    );
  }
}
