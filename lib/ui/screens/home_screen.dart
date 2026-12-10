import 'package:flutter/material.dart';

import '../../domain/game/hexa_modes.dart';
import '../../l10n/app_localizations.dart';
import '../audio/sfx.dart';
import '../audio/sfx_scope.dart';
import '../auth/auth_scope.dart';
import '../board/cell_visual.dart';
import '../board/hex_board.dart';
import '../locale_scope.dart';
import 'auth_screen.dart';
import 'game_routes.dart';
import 'leaderboard_screen.dart';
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
      accent: Color(0xFF2F7DE1),
      shape: ['0,0', '1,0', '-1,1', '0,1'],
    ),
    _Variant(
      mode: HexaModes.hexaMerge,
      title: 'Hexa Merge',
      accent: Color(0xFFE0343A),
      shape: ['0,0', '1,0', '0,1'],
    ),
    _Variant(
      mode: HexaModes.hexaFit,
      title: 'Hexa Fit',
      accent: Color(0xFF3FBF7F),
      shape: ['0,0', '1,0', '1,-1', '0,1', '-1,1'],
    ),
    _Variant(
      mode: HexaModes.hexaSort,
      title: 'Hexa Sort',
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
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        actions: const [_LeaderboardButton(), _AccountChip(), _LanguageMenu()],
      ),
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
                        l10n.homeTitle,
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
                        l10n.homeSubtitle,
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
    required this.accent,
    required this.shape,
  });

  final HexaModes mode;
  final String title;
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
    final l10n = AppLocalizations.of(context);
    final description = switch (variant.mode) {
      HexaModes.hexaLine => l10n.variantLinesDescription,
      HexaModes.hexaMerge => l10n.variantMergeDescription,
      HexaModes.hexaFit => l10n.variantFitDescription,
      _ => l10n.variantSortDescription,
    };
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
                    description,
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

/// Discrete retro trophy button opening the global leaderboard screen.
class _LeaderboardButton extends StatelessWidget {
  const _LeaderboardButton();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      key: const ValueKey('home-leaderboard-button'),
      tooltip: l10n.leaderboardTooltip,
      icon: const PixelIcon(
        Icons.emoji_events_rounded,
        color: RetroPalette.gold,
      ),
      onPressed: () {
        SfxScope.of(context).play(Sfx.tap);
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const LeaderboardScreen()),
        );
      },
    );
  }
}

/// Discrete retro chip showing GUEST or the signed-in username.
class _AccountChip extends StatelessWidget {
  const _AccountChip();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = AuthScope.maybeOf(context);
    final session = auth?.session;
    final label = session?.username ?? l10n.authGuestLabel;
    final accent = session != null ? RetroPalette.mint : RetroPalette.gold;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: Tooltip(
        message: l10n.authAccountTooltip,
        child: InkWell(
          key: const ValueKey('home-account-button'),
          onTap: () {
            SfxScope.of(context).play(Sfx.tap);
            Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const AuthScreen()));
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: RetroPalette.panelLight,
              border: Border.all(
                color: RetroPalette.outline,
                width: RetroPalette.outlineWidth,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PixelIcon(
                    session != null
                        ? Icons.verified_user_rounded
                        : Icons.person_outline_rounded,
                    color: accent,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: RetroPalette.fontFamily,
                      fontSize: 8,
                      color: session != null
                          ? RetroPalette.gold
                          : RetroPalette.cream,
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

/// Switches the app language at runtime; "device" follows the system locale.
class _LanguageMenu extends StatelessWidget {
  const _LanguageMenu();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = LocaleScope.of(context);
    return PopupMenuButton<Locale?>(
      key: const ValueKey('language-menu'),
      tooltip: l10n.languageTooltip,
      icon: const PixelIcon(Icons.language_rounded),
      initialValue: locale.value,
      onSelected: (selected) => locale.value = selected,
      itemBuilder: (_) => [
        PopupMenuItem<Locale?>(value: null, child: Text(l10n.languageSystem)),
        PopupMenuItem<Locale?>(
          value: const Locale('en'),
          child: Text(l10n.languageEnglish),
        ),
        PopupMenuItem<Locale?>(
          value: const Locale('es'),
          child: Text(l10n.languageSpanish),
        ),
      ],
    );
  }
}
