import 'dart:math' as math;

import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/game/game_outcome.dart';
import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import '../../domain/progress/progress_entry.dart';
import '../../infrastructure/hexa_suite_composition.dart';
import '../../l10n/app_localizations.dart';
import 'game_end_panels.dart';
import 'game_hud.dart';

/// What the end panel shows about the player's stored best.
typedef EndRecord = ({bool newBest, GameStat? previousBest, int? stars});

/// The stored best of one game, read from saved progress only.
///
/// [capture] runs when a game starts, before this run can be saved, so the
/// end panel compares against the best that existed before it.
abstract interface class GameRecord {
  Future<void> capture();

  Future<EndRecord> judge(GameSnapshotDto end, AppLocalizations l10n);
}

/// Lines and Merge: the best final score of the mode.
///
/// TODO(progress): Merge's best tile is not stored yet (team decision
/// pending), so only the score is compared.
final class ScoreRecord implements GameRecord {
  ScoreRecord(this._suite, this._mode);

  final HexaSuiteComposition _suite;
  final HexaModes _mode;
  int? _previous;

  @override
  Future<void> capture() async {
    final progress = await _suite.loadProgress.execute(_mode);
    _previous = progress.entries
        .whereType<ScoreEntry>()
        .map((entry) => entry.points)
        .fold<int?>(null, (best, points) => math.max(best ?? points, points));
  }

  @override
  Future<EndRecord> judge(GameSnapshotDto end, AppLocalizations l10n) async {
    final previous = _previous;
    return (
      newBest: end.score > (previous ?? 0),
      previousBest: previous == null
          ? null
          : GameStat(label: l10n.endPreviousBest, value: formatScore(previous)),
      stars: null,
    );
  }
}

/// Fit: the best stars of the level.
///
/// TODO(progress): Fit's per-level best score is not stored yet (team
/// decision pending), so NEW BEST compares stars only.
final class FitLevelRecord implements GameRecord {
  FitLevelRecord(this._suite, this._levelId);

  final HexaSuiteComposition _suite;
  final LevelID _levelId;
  int? _previous;

  Future<int?> _bestStars() async {
    final levels = await _suite.listLevels.execute(_levelId.mode);
    for (final level in levels) {
      if (level.levelId == _levelId) return level.stars;
    }
    return null;
  }

  @override
  Future<void> capture() async => _previous = await _bestStars();

  @override
  Future<EndRecord> judge(GameSnapshotDto end, AppLocalizations l10n) async {
    // The best now includes this win, which was saved as the game ended.
    final best = await _bestStars();
    final previous = _previous;
    final won = end.outcome == GameOutcome.victory;
    return (
      newBest: won && best != null && (previous == null || best > previous),
      previousBest: null,
      stars: best,
    );
  }
}

/// Sort: the fewest moves that completed the level.
final class SortLevelRecord implements GameRecord {
  SortLevelRecord(this._suite, this._levelId);

  final HexaSuiteComposition _suite;
  final LevelID _levelId;
  int? _previous;

  @override
  Future<void> capture() async {
    final progress = await _suite.loadProgress.execute(_levelId.mode);
    _previous = progress.entries
        .whereType<LevelCompleted>()
        .where((entry) => entry.levelId == _levelId)
        .map((entry) => entry.moves)
        .fold<int?>(null, (best, moves) => math.min(best ?? moves, moves));
  }

  @override
  Future<EndRecord> judge(GameSnapshotDto end, AppLocalizations l10n) async {
    final previous = _previous;
    final won = end.outcome == GameOutcome.victory;
    return (
      newBest: won && (previous == null || end.moves < previous),
      previousBest: previous == null
          ? null
          : GameStat(label: l10n.endPreviousBest, value: '$previous'),
      stars: null,
    );
  }
}
