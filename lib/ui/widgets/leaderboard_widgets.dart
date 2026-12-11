import 'package:flutter/material.dart';

import '../../application/dtos/leaderboard_dtos.dart';
import '../../l10n/app_localizations.dart';
import '../theme/retro_palette.dart';
import 'online_widgets.dart';
import 'pixel_icon.dart';

const _rowText = TextStyle(
  fontFamily: RetroPalette.fontFamily,
  fontSize: 9,
  color: RetroPalette.cream,
);

/// The value a leaderboard entry is ranked by: stars, moves or points.
class LeaderboardMetric extends StatelessWidget {
  const LeaderboardMetric({
    super.key,
    required this.item,
    this.color = RetroPalette.cream,
  });

  final LeaderboardItemDto item;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stars = item.stars;
    if (stars != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var star = 1; star <= 3; star++)
            PixelIcon(
              star <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 14,
              color: RetroPalette.gold,
            ),
        ],
      );
    }
    final moves = item.bestMoves;
    return Text(
      moves != null
          ? l10n.leaderboardMoves(moves)
          : l10n.leaderboardPoints(item.bestScore ?? 0),
      maxLines: 1,
      style: _rowText.copyWith(color: color),
    );
  }
}

/// Chunky gold, silver and bronze podium for the first three entries,
/// laid out as 2nd, 1st, 3rd.
class LeaderboardPodium extends StatelessWidget {
  const LeaderboardPodium({super.key, required this.items});

  /// Up to three entries, best first.
  final List<LeaderboardItemDto> items;

  static const _faces = [
    RetroPalette.gold,
    Color(0xFFC9C3D6),
    Color(0xFFD9662B),
  ];
  static const _sides = [
    Color(0xFF8A5F10),
    Color(0xFF6E6880),
    Color(0xFF7A3510),
  ];
  static const _bases = [56.0, 38.0, 26.0];

  @override
  Widget build(BuildContext context) {
    return Row(
      key: const ValueKey('leaderboard-podium'),
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final place in const [1, 0, 2])
          Expanded(
            child: place < items.length
                ? _slot(items[place], place)
                : const SizedBox.shrink(),
          ),
      ],
    );
  }

  Widget _slot(LeaderboardItemDto item, int place) {
    final first = place == 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        key: ValueKey('leaderboard-row-${item.rank}'),
        mainAxisSize: MainAxisSize.min,
        children: [
          ChunkyHex(
            width: first ? 64 : 52,
            color: _faces[place],
            sideColor: _sides[place],
            child: Text(
              '${item.rank}',
              style: TextStyle(
                fontFamily: RetroPalette.fontFamily,
                fontSize: first ? 18 : 14,
                color: RetroPalette.outline,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.username,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _rowText.copyWith(fontSize: 8),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: LeaderboardMetric(item: item, color: RetroPalette.gold),
          ),
          const SizedBox(height: 8),
          Container(
            height: _bases[place],
            decoration: const BoxDecoration(
              color: RetroPalette.panel,
              border: Border(top: _edge, left: _edge, right: _edge),
            ),
            alignment: Alignment.topCenter,
            child: Container(height: 3, color: _faces[place]),
          ),
        ],
      ),
    );
  }

  static const _edge = BorderSide(color: RetroPalette.outline, width: 3);
}

/// The entries below the podium, stacked inside one dark panel.
class LeaderboardList extends StatelessWidget {
  const LeaderboardList({
    super.key,
    required this.items,
    required this.currentUsername,
  });

  final List<LeaderboardItemDto> items;
  final String? currentUsername;

  @override
  Widget build(BuildContext context) {
    return OnlinePanel(
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            Container(
              decoration: BoxDecoration(
                border: i == 0
                    ? null
                    : const Border(
                        top: BorderSide(color: RetroPalette.outline, width: 3),
                      ),
              ),
              child: _row(items[i]),
            ),
        ],
      ),
    );
  }

  Widget _row(LeaderboardItemDto item) {
    final isCurrentUser = item.username == currentUsername;
    return Container(
      key: ValueKey('leaderboard-row-${item.rank}'),
      height: 44,
      color: isCurrentUser ? RetroPalette.panelLight : null,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text(
              '#${item.rank}',
              style: _rowText.copyWith(color: RetroPalette.muted),
            ),
          ),
          Expanded(
            child: Text(
              item.username,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _rowText.copyWith(
                color: isCurrentUser ? RetroPalette.gold : RetroPalette.cream,
              ),
            ),
          ),
          const SizedBox(width: 12),
          LeaderboardMetric(item: item),
        ],
      ),
    );
  }
}

/// The player's own entry, pinned under the list with a gold border.
class LeaderboardOwnRow extends StatelessWidget {
  const LeaderboardOwnRow({super.key, required this.item});

  final LeaderboardItemDto item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OnlinePanel(
      color: RetroPalette.panel,
      borderColor: RetroPalette.gold,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SizedBox(
        height: 46,
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: Text(
                '#${item.rank}',
                style: _rowText.copyWith(color: RetroPalette.gold),
              ),
            ),
            Expanded(
              child: Text(
                l10n.leaderboardYouLabel(item.username),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _rowText,
              ),
            ),
            const SizedBox(width: 12),
            LeaderboardMetric(item: item, color: RetroPalette.gold),
          ],
        ),
      ),
    );
  }
}

/// Guest view: an empty dimmed board behind a lock panel with SIGN IN.
class LeaderboardLockedView extends StatelessWidget {
  const LeaderboardLockedView({super.key, required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        const ExcludeSemantics(
          child: Opacity(opacity: 0.18, child: OnlinePanel(child: SizedBox())),
        ),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: OnlinePanel(
                key: const ValueKey('leaderboard-auth-required'),
                topAccent: RetroPalette.gold,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 26,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: PixelIcon(
                        Icons.lock_rounded,
                        color: RetroPalette.gold,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      l10n.leaderboardLockedTitle,
                      textAlign: TextAlign.center,
                      style: _rowText.copyWith(
                        fontSize: 14,
                        height: 1.5,
                        color: RetroPalette.gold,
                        shadows: const [
                          Shadow(
                            color: RetroPalette.outline,
                            offset: Offset(2, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      l10n.leaderboardLockedBody,
                      textAlign: TextAlign.center,
                      style: _rowText.copyWith(
                        fontSize: 8,
                        height: 1.9,
                        color: RetroPalette.muted,
                      ),
                    ),
                    const SizedBox(height: 18),
                    OnlineWideButton(
                      key: const ValueKey('leaderboard-sign-in-button'),
                      label: l10n.leaderboardSignInButton,
                      onPressed: onSignIn,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A centered message panel for the empty and error states.
class LeaderboardMessagePanel extends StatelessWidget {
  const LeaderboardMessagePanel({
    super.key,
    required this.message,
    required this.accent,
    this.actionLabel,
    this.actionKey,
    this.onAction,
  });

  final String message;
  final Color accent;
  final String? actionLabel;
  final Key? actionKey;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: OnlinePanel(
            topAccent: accent,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: _rowText.copyWith(height: 1.9),
                ),
                if (actionLabel != null) ...[
                  const SizedBox(height: 18),
                  OnlineWideButton(
                    key: actionKey,
                    label: actionLabel!,
                    onPressed: onAction,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
