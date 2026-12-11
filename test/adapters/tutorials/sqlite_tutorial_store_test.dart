import 'package:flutter_test/flutter_test.dart';

import '../../_support/apis/sqlite_tutorial_store_test_api.dart';

void main() {
  group('SqliteTutorialStore', () {
    late SqliteTutorialStoreTestApi api;

    setUp(() {
      api = SqliteTutorialStoreTestApi();
    });

    tearDown(() async {
      await api.dispose();
    });

    test(
      'should_report_every_tutorial_as_not_seen_on_a_fresh_install',
      () async {
        // Arrange
        api.givenAFreshInstall();

        // Assert
        for (final id in <String>[
          'lines',
          'merge',
          'fit-1',
          'fit-2',
          'sort-1',
        ]) {
          await api.thenTheTutorialWasNotSeen(id);
        }
      },
    );

    test('should_mark_only_the_given_tutorial_as_seen', () async {
      // Arrange
      api.givenAFreshInstall();

      // Act
      await api.whenTheTutorialIsMarkedSeen('sort-1');

      // Assert
      await api.thenTheTutorialWasSeen('sort-1');
      await api.thenTheTutorialWasNotSeen('lines');
      await api.thenTheTutorialWasNotSeen('merge');
      await api.thenTheTutorialWasNotSeen('fit-1');
      await api.thenTheTutorialWasNotSeen('fit-2');
    });

    test('should_accept_marking_the_same_tutorial_twice', () async {
      // Arrange
      api.givenAFreshInstall();
      await api.givenTheTutorialWasSeen('fit-1');

      // Act
      await api.whenTheTutorialIsMarkedSeen('fit-1');

      // Assert
      await api.thenTheTutorialWasSeen('fit-1');
    });

    test('should_remember_seen_tutorials_after_an_app_restart', () async {
      // Arrange
      api.givenAFreshInstall();
      await api.givenTheTutorialWasSeen('lines');

      // Act
      await api.whenTheAppRestarts();

      // Assert
      await api.thenTheTutorialWasSeen('lines');
      await api.thenTheTutorialWasNotSeen('merge');
    });
  });
}
