import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../board/cell_visual.dart';
import '../theme/retro_palette.dart';
import 'game_dialogs.dart';

/// Tells the Merge player the goal tile was reached; the run goes on.
class GoalReachedPanel extends StatelessWidget {
  const GoalReachedPanel({
    super.key,
    required this.value,
    required this.onKeepPlaying,
  });

  /// The goal tile value that was reached.
  final int value;
  final VoidCallback onKeepPlaying;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GameDialogPanel(
      key: const ValueKey('goal-reached'),
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      gap: 14,
      children: [
        Center(
          child: Text(
            l10n.goalReachedTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: RetroPalette.fontFamily,
              fontSize: 18,
              color: RetroPalette.gold,
              shadows: [
                Shadow(color: RetroPalette.outline, offset: Offset(2, 2)),
              ],
            ),
          ),
        ),
        Center(
          child: Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: CellPalette.merge(value),
              border: Border.all(color: RetroPalette.outline, width: 3),
            ),
            child: Text(
              '$value',
              style: const TextStyle(
                fontFamily: RetroPalette.fontFamily,
                fontSize: 16,
                color: RetroPalette.cream,
                shadows: [
                  Shadow(color: RetroPalette.outline, offset: Offset(2, 2)),
                ],
              ),
            ),
          ),
        ),
        Text(
          l10n.goalReachedMessage,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: RetroPalette.fontFamily,
            fontSize: 8,
            height: 1.8,
            color: RetroPalette.muted,
          ),
        ),
        WideButton(
          key: const ValueKey('goal-keep-playing'),
          label: l10n.goalKeepPlaying,
          onPressed: onKeepPlaying,
          height: 52,
        ),
      ],
    );
  }
}
