import '../../application/dtos/snapshot_dtos.dart';
import '../../l10n/app_localizations.dart';
import 'game_hud.dart';

/// The Hexa Merge HUD stat: the goal tile until the run reaches it, then the
/// best tile on the board, since play goes on after the goal.
GameStat mergeGoalStat(
  MergeStateDetailsDto details, {
  required int bestTile,
  required AppLocalizations l10n,
}) => details.goalReached
    ? GameStat(label: l10n.statBestTile, value: '$bestTile')
    : GameStat(label: l10n.statGoal, value: '${details.targetValue}');
