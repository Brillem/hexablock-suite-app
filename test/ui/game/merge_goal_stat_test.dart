import 'package:flutter_test/flutter_test.dart';

import '../../_support/apis/merge_hud_test_api.dart';

void main() {
  group('Merge HUD goal stat', () {
    test('should_show_the_goal_tile_before_it_is_reached', () {
      // Given
      final api = MergeHudTestApi().givenARun(
        goal: 256,
        bestTile: 64,
        goalReached: false,
      );

      // When
      api.whenTheHudIsBuiltIn('en');

      // Then
      api.thenStatReads('Goal', '256');
    });

    test('should_show_the_best_tile_once_the_goal_is_reached', () {
      // Given
      final api = MergeHudTestApi().givenARun(
        goal: 256,
        bestTile: 512,
        goalReached: true,
      );

      // When
      api.whenTheHudIsBuiltIn('en');

      // Then
      api.thenStatReads('Best tile', '512');
    });

    test('should_name_the_goal_in_spanish', () {
      // Given
      final api = MergeHudTestApi().givenARun(
        goal: 256,
        bestTile: 8,
        goalReached: false,
      );

      // When
      api.whenTheHudIsBuiltIn('es');

      // Then
      api.thenStatReads('Meta', '256');
    });
  });
}
