import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/dtos/snapshot_dtos.dart';
import 'package:hexablock_suite/l10n/app_localizations.dart';
import 'package:hexablock_suite/ui/game/game_hud.dart';
import 'package:hexablock_suite/ui/game/merge_goal_stat.dart';

/// Testing API for the Hexa Merge HUD stat that shows the goal tile until it
/// is reached and the best tile afterwards.
final class MergeHudTestApi {
  late MergeStateDetailsDto _details;
  late int _bestTile;
  late GameStat _stat;

  // --- GIVEN ---

  MergeHudTestApi givenARun({
    required int goal,
    required int bestTile,
    required bool goalReached,
  }) {
    _details = MergeStateDetailsDto(
      targetValue: goal,
      spawnEvery: 1,
      goalReached: goalReached,
    );
    _bestTile = bestTile;
    return this;
  }

  // --- WHEN ---

  MergeHudTestApi whenTheHudIsBuiltIn(String languageCode) {
    _stat = mergeGoalStat(
      _details,
      bestTile: _bestTile,
      l10n: lookupAppLocalizations(Locale(languageCode)),
    );
    return this;
  }

  // --- THEN ---

  MergeHudTestApi thenStatReads(String label, String value) {
    expect((_stat.label, _stat.value), (label, value));
    return this;
  }
}
