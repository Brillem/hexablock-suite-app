import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../audio/sfx.dart';
import '../audio/sfx_scope.dart';
import '../auth/auth_scope.dart';
import '../screens/auth_screen.dart';
import '../screens/leaderboard_screen.dart';
import '../theme/retro_palette.dart';
import '../widgets/pixel_icon.dart';
import 'home_pixel_icons.dart';
import 'language_popover.dart';
import 'square_button.dart';

/// Account chip on the left; leaderboard, sound and language on the right.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  void _push(BuildContext context, Widget page) {
    SfxScope.of(context).play(Sfx.tap);
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sfx = SfxScope.of(context);
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: _AccountChip(
              onPressed: () => _push(context, const AuthScreen()),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SquareButton(
          key: const ValueKey('home-leaderboard-button'),
          tooltip: l10n.leaderboardTooltip,
          onPressed: () => _push(context, const LeaderboardScreen()),
          child: const PixelBitmapIcon(
            HomePixelIcons.trophy,
            color: RetroPalette.gold,
          ),
        ),
        const SizedBox(width: 10),
        ValueListenableBuilder<bool>(
          valueListenable: sfx.muted,
          builder: (context, muted, _) => SquareButton(
            key: const ValueKey('home-sound-button'),
            tooltip: muted ? l10n.tooltipUnmute : l10n.tooltipMute,
            onPressed: sfx.toggleMute,
            child: PixelIcon(
              muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
              color: RetroPalette.muted,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Builder(
          // Its own context, so the popover can anchor to this button.
          builder: (buttonContext) => SquareButton(
            key: const ValueKey('language-menu'),
            tooltip: l10n.languageTooltip,
            onPressed: () {
              sfx.play(Sfx.tap);
              showLanguagePopover(buttonContext);
            },
            child: const PixelBitmapIcon(
              HomePixelIcons.globe,
              color: RetroPalette.muted,
            ),
          ),
        ),
      ],
    );
  }
}

/// GUEST, or the username when signed in.
class _AccountChip extends StatelessWidget {
  const _AccountChip({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = AuthScope.maybeOf(context)?.session;
    final color = session == null ? RetroPalette.muted : RetroPalette.gold;
    return SquareButton(
      key: const ValueKey('home-account-button'),
      width: null,
      tooltip: l10n.authAccountTooltip,
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PixelBitmapIcon(HomePixelIcons.person, size: 16, color: color),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                session?.username ?? l10n.authGuestLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: RetroPalette.fontFamily,
                  fontSize: 8,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
