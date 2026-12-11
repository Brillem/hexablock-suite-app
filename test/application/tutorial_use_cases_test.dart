import 'package:flutter_test/flutter_test.dart';

import '../_support/apis/hexa_suite_test_api.dart';

void main() {
  group('ShouldShowTutorialUseCase and MarkTutorialSeenUseCase', () {
    test('should_show_the_tutorial_the_first_time', () async {
      // Given
      final api = HexaSuiteTestApi();

      // When
      await api.whenTheTutorialIsCheckedFor('merge');

      // Then
      api.thenTheTutorialShows();
    });

    test('should_not_show_the_tutorial_again_once_it_was_seen', () async {
      // Given
      final api = await HexaSuiteTestApi().givenTheTutorialWasSeen('merge');

      // When
      await api.whenTheTutorialIsCheckedFor('merge');

      // Then
      api.thenTheTutorialDoesNotShow();
    });

    test('should_still_show_the_tutorial_not_yet_seen', () async {
      // Given
      final api = await HexaSuiteTestApi().givenTheTutorialWasSeen('merge');

      // When
      await api.whenTheTutorialIsCheckedFor('fit-1');

      // Then
      api.thenTheTutorialShows();
    });
  });
}
