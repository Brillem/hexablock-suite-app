import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../_support/apis/home_levels_test_api.dart';
import '../_support/mothers/auth_mother.dart';

void main() {
  group('HomeScreen', () {
    testWidgets('should_tag_every_game_as_new_when_nothing_was_played', (
      tester,
    ) async {
      // Arrange
      final api = HomeLevelsTestApi(tester);
      addTearDown(api.dispose);

      // Act
      await api.givenHome();

      // Assert
      for (final mode in HexaModes.values) {
        api.thenCardShows(mode, 'NEW');
      }
      api
        ..thenCardShows(HexaModes.hexaFit, '0/6')
        ..thenCardShows(HexaModes.hexaSort, '0/2')
        ..thenTextIsVisible('0 / 6')
        ..thenTextIsVisible('GUEST');
    });

    testWidgets('should_show_stored_best_score_and_stars_when_played', (
      tester,
    ) async {
      // Arrange
      final api = HomeLevelsTestApi(tester);
      addTearDown(api.dispose);
      await api.givenLinesScore(900);
      await api.givenLinesScore(1240);
      await api.givenFitLevelRated(1, 2);

      // Act
      await api.givenHome();

      // Assert
      api
        ..thenCardShows(HexaModes.hexaLine, '1,240')
        ..thenCardDoesNotShow(HexaModes.hexaLine, 'NEW')
        ..thenCardShows(HexaModes.hexaFit, '2/6')
        ..thenCardDoesNotShow(HexaModes.hexaFit, 'NEW')
        ..thenCardShows(HexaModes.hexaMerge, 'NEW')
        ..thenTextIsVisible('2 / 6');
    });

    testWidgets(
      'should_show_the_stored_best_tile_on_the_merge_card_when_played',
      (tester) async {
        // Arrange
        final api = HomeLevelsTestApi(tester);
        addTearDown(api.dispose);
        await api.givenMergeRun(3000, bestTile: 256);
        await api.givenMergeRun(500, bestTile: 512);

        // Act
        await api.givenHome();

        // Assert
        api
          ..thenCardShows(HexaModes.hexaMerge, 'BEST TILE')
          ..thenCardShows(HexaModes.hexaMerge, '512')
          ..thenCardDoesNotShow(HexaModes.hexaMerge, 'NEW');
      },
    );

    testWidgets(
      'should_show_the_best_merge_score_when_no_best_tile_was_stored',
      (tester) async {
        // Arrange
        final api = HomeLevelsTestApi(tester);
        addTearDown(api.dispose);
        await api.givenMergeRun(1500);

        // Act
        await api.givenHome();

        // Assert
        api
          ..thenCardShows(HexaModes.hexaMerge, 'BEST')
          ..thenCardShows(HexaModes.hexaMerge, '1,500');
      },
    );

    testWidgets('should_show_the_username_in_the_header_when_signed_in', (
      tester,
    ) async {
      // Arrange
      final api = HomeLevelsTestApi(tester);
      addTearDown(api.dispose);

      // Act
      await api.givenHome(
        session: AuthMother.activeSession(username: 'retro_player'),
      );

      // Assert
      api.thenTextIsVisible('retro_player');
    });

    testWidgets('should_switch_language_from_the_popover_and_close_outside', (
      tester,
    ) async {
      // Arrange
      final api = HomeLevelsTestApi(tester);
      addTearDown(api.dispose);
      await api.givenHome();
      await api.whenTapped('language-menu');
      api.thenPopoverIsOpen(true);

      // Act
      await api.whenTapped('language-option-es');

      // Assert
      api
        ..thenSelectedLanguageIs('es')
        ..thenTextIsVisible('IDIOMA');

      // Act
      await api.whenTapped('language-option-device');
      api.thenSelectedLanguageIs(null);
      await api.whenTappedOutsideThePopover();

      // Assert
      api.thenPopoverIsOpen(false);
    });
  });
}
