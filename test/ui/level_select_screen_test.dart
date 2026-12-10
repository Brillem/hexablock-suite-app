import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/ui/level_select/level_honeycomb.dart';

import '../_support/apis/home_levels_test_api.dart';

void main() {
  group('LevelSelectScreen', () {
    testWidgets('should_select_the_first_level_and_keep_the_next_one_locked', (
      tester,
    ) async {
      // Arrange
      final api = HomeLevelsTestApi(tester);
      addTearDown(api.dispose);
      await api.givenFitLevelSelect();

      // Act
      await api.whenTapped('level-hexaFit-2');

      // Assert
      api
        ..thenPanelShows('LEVEL 1')
        ..thenPanelShows('1')
        ..thenTextIsVisible('0/2 CLEARED');
    });

    testWidgets('should_suggest_the_next_level_and_let_the_player_go_back', (
      tester,
    ) async {
      // Arrange
      final api = HomeLevelsTestApi(tester);
      addTearDown(api.dispose);
      await api.givenFitLevelRated(1, 3);

      // Act
      await api.givenFitLevelSelect();

      // Assert: level 2 has two pieces and no best yet.
      api
        ..thenPanelShows('LEVEL 2')
        ..thenPanelShows('2')
        ..thenPanelShows('-');

      // Act
      await api.whenTapped('level-hexaFit-1');

      // Assert
      api
        ..thenPanelShows('LEVEL 1')
        ..thenPanelShows('3/3');
    });

    testWidgets('should_open_the_selected_level_when_play_is_tapped', (
      tester,
    ) async {
      // Arrange
      final api = HomeLevelsTestApi(tester);
      addTearDown(api.dispose);
      await api.givenFitLevelSelect();

      // Act
      await api.whenTapped('level-play-button');

      // Assert
      api.thenFitGameIsOpen();
    });
  });

  group('LevelHoneycomb.positions', () {
    test('should_lay_ten_levels_in_rows_of_three_four_and_three', () {
      // Act
      final positions = LevelHoneycomb.positions(10);

      // Assert
      expect(positions.map((p) => p.dy).toList(), [
        0, 0, 0, 68, 68, 68, 68, 136, 136, 136, //
      ]);
      expect(positions.first, const Offset(40, 0));
      expect(positions[3], const Offset(0, 68));
    });

    test('should_center_a_short_last_row_on_the_grid', () {
      // Act
      final positions = LevelHoneycomb.positions(15);

      // Assert: the fifteenth level sits in the middle slot of its row.
      expect(positions.last, const Offset(120, 272));
    });
  });
}
