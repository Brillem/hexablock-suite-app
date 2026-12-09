import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import '../../l10n/app_localizations.dart';
import 'fit_screen.dart';
import 'merge_screen.dart';
import 'tray_game_screen.dart';

/// Builds the screen of each variant, so navigation stays in one place.
abstract final class GameRoutes {
  static Widget lines() => Builder(
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return TrayGameScreen(
        title: 'Hexa Lines',
        defeatMessage: l10n.defeatNoPieceFits,
        start: (suite) => suite.startRun.execute(
          StartRunCommand<Object>(
            mode: HexaModes.hexaLine,
            options: LinesOptionsDto(seed: math.Random().nextInt(1 << 31)),
          ),
        ),
        stats: (snapshot) => [
          (
            label: l10n.statScore,
            value: '${snapshot.score}',
            icon: Icons.star_rounded,
          ),
          // The streak multiplier the next line clear would get.
          (
            label: l10n.statMultiplier,
            value: switch (snapshot.variant.details) {
              LinesStateDetailsDto(:final streak) => '×${streak + 1}',
              _ => '×1',
            },
            icon: Icons.local_fire_department_rounded,
          ),
          (
            label: l10n.statMoves,
            value: '${snapshot.moves}',
            icon: Icons.touch_app,
          ),
        ],
      );
    },
  );

  static Widget merge() => const MergeScreen();

  /// The screen of level [index] in [levels], with a "Next level" action.
  static Widget level(List<LevelID> levels, int index) {
    return Builder(builder: (context) => _level(context, levels, index));
  }

  static Widget _level(BuildContext context, List<LevelID> levels, int index) {
    final l10n = AppLocalizations.of(context);
    final levelId = levels[index];
    final next = index + 1 < levels.length
        ? (
            label: l10n.nextLevel,
            onPressed: (BuildContext context) => Navigator.of(context)
                .pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => level(levels, index + 1),
                  ),
                ),
          )
        : null;
    return switch (levelId.mode) {
      HexaModes.hexaFit => FitScreen(
        key: ValueKey(levelId.key),
        levelId: levelId,
        nextAction: next,
      ),
      _ => TrayGameScreen(
        key: ValueKey(levelId.key),
        title: l10n.levelTitle('Hexa Sort', levelId.id),
        victoryMessage: l10n.victoryAllGoals,
        nextAction: next,
        start: (suite) =>
            suite.startLevel.execute(StartLevelCommand(levelId: levelId)),
        stats: (snapshot) => [
          (
            label: l10n.statGoals,
            value: switch (snapshot.variant.details) {
              SortStateDetailsDto(:final goalsDone, :final goalsTarget) =>
                '$goalsDone / $goalsTarget',
              _ => '-',
            },
            icon: Icons.flag_rounded,
          ),
          (
            label: l10n.statScore,
            value: '${snapshot.score}',
            icon: Icons.star_rounded,
          ),
          (
            label: l10n.statMoves,
            value: '${snapshot.moves}',
            icon: Icons.touch_app,
          ),
        ],
      ),
    };
  }
}
