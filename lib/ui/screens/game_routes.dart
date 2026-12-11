import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/cells/stack.dart' as domain;
import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import '../../l10n/app_localizations.dart';
import '../game/game_hud.dart';
import '../game/game_records.dart';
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
        modeName: 'Hexa Lines',
        accent: ModeAccent.lines,
        defeatMessage: l10n.defeatNoPieceFits,
        tutorialId: 'lines',
        tutorialGoal: TrayTutorialGoal.clearLine,
        resumes: HexaModes.hexaLine,
        record: (suite) => ScoreRecord(suite, HexaModes.hexaLine),
        start: (suite) => suite.startRun.execute(
          StartRunCommand<Object>(
            mode: HexaModes.hexaLine,
            options: LinesOptionsDto(seed: math.Random().nextInt(1 << 31)),
          ),
        ),
        stats: (snapshot) {
          final streak = switch (snapshot.variant.details) {
            LinesStateDetailsDto(:final streak) => streak,
            _ => 0,
          };
          return [
            GameStat(
              label: l10n.statScore,
              value: '${snapshot.score}',
              gold: true,
            ),
            // The streak multiplier the next line clear would get; the cell
            // turns red while a streak is running.
            GameStat(
              label: l10n.statCombo,
              value: '×${streak + 1}',
              hot: streak > 0,
            ),
            GameStat(label: l10n.statMoves, value: '${snapshot.moves}'),
          ];
        },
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
        title: l10n.modeLevel('Sort', '${levelId.id}'),
        modeName: 'Hexa Sort',
        accent: ModeAccent.sort,
        caption: l10n.levelTitle('Hexa Sort', levelId.id),
        inLevel: true,
        nextAction: next,
        record: (suite) => SortLevelRecord(suite, levelId),
        stackRoom: domain.Stack.capacity,
        tutorialId: levelId.id == 1 ? 'sort-1' : null,
        tutorialGoal: TrayTutorialGoal.completeStack,
        resumes: HexaModes.hexaSort,
        level: levelId,
        start: (suite) =>
            suite.startLevel.execute(StartLevelCommand(levelId: levelId)),
        stats: (snapshot) {
          final (done, target) = switch (snapshot.variant.details) {
            SortStateDetailsDto(:final goalsDone, :final goalsTarget) => (
              goalsDone,
              goalsTarget,
            ),
            _ => (0, 0),
          };
          return [
            GameStat(
              label: l10n.statGoals,
              value: '$done/$target',
              gold: true,
              progress: target == 0 ? 0 : done / target,
            ),
            GameStat(label: l10n.statScore, value: '${snapshot.score}'),
            GameStat(label: l10n.statMoves, value: '${snapshot.moves}'),
          ];
        },
      ),
    };
  }
}
