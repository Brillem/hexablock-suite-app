import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../_support/apis/hexa_suite_test_api.dart';

void main() {
  group('ShouldShowTutorialUseCase and MarkTutorialSeenUseCase', () {
    test('should_show_the_tutorial_on_the_first_play_of_a_mode', () async {
      // Given
      final api = HexaSuiteTestApi();

      // When
      await api.whenTheTutorialIsCheckedFor(HexaModes.hexaMerge);

      // Then
      api.thenTheTutorialShows();
    });

    test('should_not_show_the_tutorial_again_once_it_was_seen', () async {
      // Given
      final api = await HexaSuiteTestApi().givenTheTutorialWasSeen(
        HexaModes.hexaMerge,
      );

      // When
      await api.whenTheTutorialIsCheckedFor(HexaModes.hexaMerge);

      // Then
      api.thenTheTutorialDoesNotShow();
    });

    test('should_still_show_the_tutorial_of_a_mode_not_yet_played', () async {
      // Given
      final api = await HexaSuiteTestApi().givenTheTutorialWasSeen(
        HexaModes.hexaMerge,
      );

      // When
      await api.whenTheTutorialIsCheckedFor(HexaModes.hexaFit);

      // Then
      api.thenTheTutorialShows();
    });
  });
}
