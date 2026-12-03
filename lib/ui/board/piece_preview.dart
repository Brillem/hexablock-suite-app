import 'package:flutter/material.dart';

import 'cell_visual.dart';
import 'hex_board.dart';

/// A tappable tray card that draws a piece with the shared [HexBoard].
class PiecePreview extends StatelessWidget {
  const PiecePreview({
    super.key,
    required this.components,
    required this.visual,
    this.selected = false,
    this.onTap,
    this.size = 88,
  });

  /// Relative `q,r` keys of the piece cells.
  final List<String> components;
  final CellVisual visual;
  final bool selected;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? scheme.primary : Colors.transparent,
          width: 2.5,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: HexBoard(
              positions: components,
              cells: {for (final key in components) key: visual},
              drawEmpty: false,
              gap: 0.08,
            ),
          ),
        ),
      ),
    );
  }
}
