import 'package:flutter/material.dart';

import '../../domain/game/hexa_modes.dart';
import '../audio/sfx.dart';
import '../audio/sfx_scope.dart';
import '../board/cell_visual.dart';
import '../board/hex_board.dart';
import 'game_routes.dart';
import '../theme/retro_palette.dart';
import '../widgets/felt_background.dart';
import '../widgets/pixel_panel.dart';
import '../widgets/pixel_icon.dart';
import 'level_select_screen.dart';

/// The four variants as cards.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _variants = [
    _Variant(
      mode: HexaModes.hexaLine,
      title: 'Hexa Lines',
      description: 'Drop pieces and clear full lines. How long can you last?',
      accent: Color(0xFF2F7DE1),
      shape: ['0,0', '1,0', '-1,1', '0,1'],
    ),
    _Variant(
      mode: HexaModes.hexaMerge,
      title: 'Hexa Merge',
      description: 'Slide one tile at a time and merge your way to 2048.',
      accent: Color(0xFFE0343A),
      shape: ['0,0', '1,0', '0,1'],
    ),
    _Variant(
      mode: HexaModes.hexaFit,
      title: 'Hexa Fit',
      description: 'Rotate the pieces until they fill the figure exactly.',
      accent: Color(0xFF3FBF7F),
      shape: ['0,0', '1,0', '1,-1', '0,1', '-1,1'],
    ),
    _Variant(
      mode: HexaModes.hexaSort,
      title: 'Hexa Sort',
      description: 'Stack matching colors to clear the goals.',
      accent: Color(0xFFF2B233),
      shape: ['0,0', '1,-1', '-1,1'],
    ),
  ];

  void _open(BuildContext context, _Variant variant) {
    final page = switch (variant.mode) {
      HexaModes.hexaLine => GameRoutes.lines(),
      HexaModes.hexaMerge => GameRoutes.merge(),
      _ => LevelSelectScreen(
        mode: variant.mode,
        title: variant.title,
        accent: variant.accent,
      ),
    };
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: FeltBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 8),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HexaBlock',
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: RetroPalette.gold,
                          shadows: const [
                            Shadow(
                              color: RetroPalette.outline,
                              offset: Offset(2, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'SUITE - four puzzles, one hex grid',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: RetroPalette.cream,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList.separated(
                  itemCount: _variants.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => _VariantCard(
                    variant: _variants[index],
                    onTap: () {
                      SfxScope.of(context).play(Sfx.tap);
                      _open(context, _variants[index]);
                    },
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

final class _Variant {
  const _Variant({
    required this.mode,
    required this.title,
    required this.description,
    required this.accent,
    required this.shape,
  });

  final HexaModes mode;
  final String title;
  final String description;
  final Color accent;
  final List<String> shape;
}

class _VariantCard extends StatelessWidget {
  const _VariantCard({required this.variant, required this.onTap});

  final _Variant variant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      key: ValueKey('variant-${variant.mode.name}'),
      onTap: onTap,
      child: PixelPanel(
        color: RetroPalette.feltDark,
        accent: variant.accent,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: HexBoard(
                positions: variant.shape,
                cells: {
                  for (final key in variant.shape)
                    key: CellVisual(fill: variant.accent),
                },
                drawEmpty: false,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    variant.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: RetroPalette.gold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    variant.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: RetroPalette.fontFamily,
                      fontSize: 8,
                      height: 1.7,
                      color: RetroPalette.cream,
                    ),
                  ),
                ],
              ),
            ),
            PixelIcon(Icons.chevron_right_rounded, color: variant.accent),
          ],
        ),
      ),
    );
  }
}
