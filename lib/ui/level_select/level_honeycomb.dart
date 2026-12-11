import 'package:flutter/material.dart';

import '../../application/dtos/level_dtos.dart';
import '../../l10n/app_localizations.dart';
import '../theme/retro_palette.dart';
import '../widgets/pixel_icon.dart';

/// Levels as pointy-top hexes in rows that alternate between three and four.
class LevelHoneycomb extends StatelessWidget {
  const LevelHoneycomb({
    super.key,
    required this.levels,
    required this.selected,
    required this.accent,
    required this.rated,
    required this.onSelected,
  });

  final List<LevelEntryDto> levels;

  /// Index of the selected level.
  final int selected;
  final Color accent;

  /// Whether cleared levels show stars (Fit) or a check mark (Sort).
  final bool rated;
  final ValueChanged<int> onSelected;

  static const _cell = Size(80, 90);
  static const _rowStep = 68.0;
  static const _columns = 4;

  /// The position of each of [count] levels, in rows of 3, 4, 3, 4...
  ///
  /// A shorter last row is centered on whole slots, so it stays on the grid.
  static List<Offset> positions(int count) {
    final result = <Offset>[];
    for (var row = 0; result.length < count; row++) {
      final slots = row.isEven ? _columns - 1 : _columns;
      final remaining = count - result.length;
      final filled = remaining < slots ? remaining : slots;
      final firstSlot = (slots - filled) ~/ 2;
      final inset = (_columns - slots) * _cell.width / 2;
      for (var i = 0; i < filled; i++) {
        result.add(
          Offset(inset + (firstSlot + i) * _cell.width, row * _rowStep),
        );
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final places = positions(levels.length);
    final height = places.isEmpty ? 0.0 : places.last.dy + _cell.height;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: _columns * _cell.width,
        height: height,
        child: Stack(
          children: [
            for (final (index, level) in levels.indexed)
              Positioned(
                left: places[index].dx,
                top: places[index].dy,
                width: _cell.width,
                height: _cell.height,
                child: _LevelHex(
                  key: ValueKey('level-${level.levelId.key}'),
                  level: level,
                  selected: index == selected,
                  accent: accent,
                  rated: rated,
                  onTap: level.locked ? null : () => onSelected(index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LevelHex extends StatelessWidget {
  const _LevelHex({
    super.key,
    required this.level,
    required this.selected,
    required this.accent,
    required this.rated,
    required this.onTap,
  });

  final LevelEntryDto level;
  final bool selected;
  final Color accent;
  final bool rated;
  final VoidCallback? onTap;

  static const _lockedFill = Color(0xFF1C1433);
  static const _lockedIcon = Color(0xFF6E6290);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fill = level.locked
        ? _lockedFill
        : level.completed
        ? Color.alphaBlend(accent.withValues(alpha: 0.5), RetroPalette.panel)
        : RetroPalette.panelLight;
    return Semantics(
      button: !level.locked,
      selected: selected,
      label: level.locked
          ? l10n.levelSemanticsLocked(level.levelId.id)
          : l10n.levelSemanticsOpen(level.levelId.id),
      // The clip also limits taps to the hexagon, as neighbors overlap.
      child: ClipPath(
        clipper: const _HexClipper(),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: ColoredBox(
            color: selected ? RetroPalette.gold : RetroPalette.outline,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: ClipPath(
                clipper: const _HexClipper(),
                child: ColoredBox(
                  color: fill,
                  child: Center(child: _content(l10n)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(AppLocalizations l10n) {
    if (level.locked) {
      return PixelIcon(
        Icons.lock_rounded,
        label: l10n.lockedLevel,
        size: 24,
        color: _lockedIcon,
      );
    }
    final stars = level.stars ?? 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${level.levelId.id}',
          style: const TextStyle(
            fontFamily: RetroPalette.fontFamily,
            fontSize: 15,
            color: RetroPalette.cream,
            shadows: [
              Shadow(color: RetroPalette.outline, offset: Offset(2, 2)),
            ],
          ),
        ),
        const SizedBox(height: 7),
        if (!level.completed)
          Text(
            l10n.levelStatusNew,
            style: const TextStyle(
              fontFamily: RetroPalette.fontFamily,
              fontSize: 7,
              color: RetroPalette.gold,
            ),
          )
        else if (rated)
          LevelStars(stars: stars, size: 12)
        else
          const PixelIcon(
            Icons.check_rounded,
            size: 16,
            color: RetroPalette.gold,
          ),
      ],
    );
  }
}

/// Three stars, [stars] of them filled.
class LevelStars extends StatelessWidget {
  const LevelStars({super.key, required this.stars, required this.size});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var star = 1; star <= 3; star++)
          PixelIcon(
            star <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: RetroPalette.gold,
          ),
      ],
    );
  }
}

class _HexClipper extends CustomClipper<Path> {
  const _HexClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(size.width / 2, 0)
    ..lineTo(size.width, size.height * 0.25)
    ..lineTo(size.width, size.height * 0.75)
    ..lineTo(size.width / 2, size.height)
    ..lineTo(0, size.height * 0.75)
    ..lineTo(0, size.height * 0.25)
    ..close();

  @override
  bool shouldReclip(_HexClipper oldClipper) => false;
}
