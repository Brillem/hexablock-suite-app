import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/retro_palette.dart';
import '../widgets/pixel_icon.dart';
import 'game_glyphs.dart';

/// One value of the stat bar under the header.
class GameStat {
  const GameStat({
    required this.label,
    required this.value,
    this.gold = false,
    this.hot = false,
    this.progress,
  });

  final String label;
  final String value;

  /// Draws the value in gold, as the headline number of the mode.
  final bool gold;

  /// Fills the cell red, e.g. while a Lines combo is running.
  final bool hot;

  /// A 0..1 bar under the value, e.g. the Sort goals.
  final double? progress;
}

/// Accent colors of the four modes, used by the header pill.
abstract final class ModeAccent {
  static const lines = RetroPalette.blue;
  static const merge = RetroPalette.red;
  static const fit = RetroPalette.mint;
  static const sort = RetroPalette.gold;
}

const _hardShadow = BoxShadow(color: RetroPalette.shadow, offset: Offset(3, 3));

/// A 44 px square button of the game header.
class IconSquareButton extends StatelessWidget {
  const IconSquareButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final Widget icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: tooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: Opacity(
            opacity: onPressed == null ? 0.45 : 1,
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: RetroPalette.panel,
                border: Border.all(color: RetroPalette.outline, width: 3),
                boxShadow: const [_hardShadow],
              ),
              child: IconTheme.merge(
                data: const IconThemeData(color: RetroPalette.muted, size: 18),
                child: icon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The game header: back, the mode pill, an optional undo and pause.
class GameHeader extends StatelessWidget {
  const GameHeader({
    super.key,
    required this.title,
    required this.accent,
    required this.onBack,
    required this.onPause,
    this.onUndo,
    this.showUndo = false,
  });

  final String title;
  final Color accent;
  final VoidCallback onBack;
  final VoidCallback? onPause;
  final VoidCallback? onUndo;
  final bool showUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gap = SizedBox(width: showUndo ? 10 : 12);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          IconSquareButton(
            key: const ValueKey('game-back'),
            tooltip: l10n.tooltipBack,
            icon: const PixelIcon(Icons.chevron_left_rounded, size: 20),
            onPressed: onBack,
          ),
          gap,
          Expanded(
            child: Container(
              key: const ValueKey('game-mode-pill'),
              height: 44,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: RetroPalette.background,
                border: Border(
                  left: BorderSide(color: accent, width: 8),
                  top: const BorderSide(color: RetroPalette.outline, width: 3),
                  right: const BorderSide(
                    color: RetroPalette.outline,
                    width: 3,
                  ),
                  bottom: const BorderSide(
                    color: RetroPalette.outline,
                    width: 3,
                  ),
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: RetroPalette.fontFamily,
                    fontSize: 11,
                    color: RetroPalette.gold,
                  ),
                ),
              ),
            ),
          ),
          gap,
          if (showUndo) ...[
            IconSquareButton(
              key: const ValueKey('game-undo'),
              tooltip: l10n.tooltipUndo,
              icon: const PixelIcon(Icons.undo_rounded),
              onPressed: onUndo,
            ),
            gap,
          ],
          IconSquareButton(
            key: const ValueKey('game-pause'),
            tooltip: l10n.tooltipPause,
            icon: const GameGlyphIcon(GameGlyph.pause),
            onPressed: onPause,
          ),
        ],
      ),
    );
  }
}

/// One dark panel split into equal cells, one per [GameStat].
class GameStatBar extends StatelessWidget {
  const GameStatBar({super.key, required this.stats, this.shadow = true});

  final List<GameStat> stats;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: RetroPalette.background,
        border: Border.all(color: RetroPalette.outline, width: 3),
        boxShadow: [
          if (shadow)
            const BoxShadow(color: RetroPalette.shadow, offset: Offset(4, 4)),
        ],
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
              Expanded(child: _StatCell(stat: stats[i])),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.stat});

  final GameStat stat;

  @override
  Widget build(BuildContext context) {
    final valueColor = stat.hot
        ? RetroPalette.cream
        : stat.gold
        ? RetroPalette.gold
        : RetroPalette.cream;
    final progress = stat.progress;
    return Container(
      color: stat.hot ? RetroPalette.red : null,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              stat.label.toUpperCase(),
              style: TextStyle(
                fontFamily: RetroPalette.fontFamily,
                fontSize: 7,
                color: stat.hot ? RetroPalette.cream : RetroPalette.muted,
              ),
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              stat.value,
              style: TextStyle(
                fontFamily: RetroPalette.fontFamily,
                fontSize: 12,
                color: valueColor,
              ),
            ),
          ),
          if (progress != null) ...[
            const SizedBox(height: 7),
            Container(
              height: 6,
              color: RetroPalette.outline,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progress.clamp(0.0, 1.0),
                heightFactor: 1,
                child: const ColoredBox(color: RetroPalette.gold),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The gold banner shown over the board after a clear, e.g. "LINE! +60 ×2".
class BoardBanner extends StatelessWidget {
  const BoardBanner({super.key, required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontFamily: RetroPalette.fontFamily,
      color: RetroPalette.outline,
    );
    return Container(
      key: const ValueKey('board-banner'),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: RetroPalette.gold,
        border: Border.all(color: RetroPalette.outline, width: 3),
        boxShadow: const [
          BoxShadow(color: RetroPalette.shadow, offset: Offset(4, 4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: style.copyWith(fontSize: 13)),
          const SizedBox(height: 6),
          Text(detail, style: style.copyWith(fontSize: 9)),
        ],
      ),
    );
  }
}

/// A small dark chip with a colored square, e.g. Merge's next-tile countdown.
class InfoChip extends StatelessWidget {
  const InfoChip({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: RetroPalette.background,
        border: Border.all(color: RetroPalette.outline, width: 3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: RetroPalette.outline, width: 2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontFamily: RetroPalette.fontFamily,
              fontSize: 7,
              color: RetroPalette.muted,
            ),
          ),
        ],
      ),
    );
  }
}

/// One of the Fit action buttons: an icon above a short label.
class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.label,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.iconColor = RetroPalette.cream,
  });

  final String label;
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: tooltip,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: Opacity(
            opacity: onPressed == null ? 0.45 : 1,
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: RetroPalette.panel,
                border: Border.all(color: RetroPalette.outline, width: 3),
                boxShadow: const [_hardShadow],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PixelIcon(icon, size: 18, color: iconColor),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    style: const TextStyle(
                      fontFamily: RetroPalette.fontFamily,
                      fontSize: 7,
                      color: RetroPalette.muted,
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
