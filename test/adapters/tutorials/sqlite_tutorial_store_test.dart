import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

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
        for (final mode in HexaModes.values) {
          await api.thenTheTutorialWasNotSeen(mode);
        }
      },
    );

    test('should_mark_only_the_given_mode_as_seen', () async {
      // Arrange
      api.givenAFreshInstall();

      // Act
      await api.whenTheTutorialIsMarkedSeen(HexaModes.hexaSort);

      // Assert
      await api.thenTheTutorialWasSeen(HexaModes.hexaSort);
      await api.thenTheTutorialWasNotSeen(HexaModes.hexaLine);
      await api.thenTheTutorialWasNotSeen(HexaModes.hexaMerge);
      await api.thenTheTutorialWasNotSeen(HexaModes.hexaFit);
    });

    test('should_accept_marking_the_same_mode_twice', () async {
      // Arrange
      api.givenAFreshInstall();
      await api.givenTheTutorialWasSeen(HexaModes.hexaFit);

      // Act
      await api.whenTheTutorialIsMarkedSeen(HexaModes.hexaFit);

      // Assert
      await api.thenTheTutorialWasSeen(HexaModes.hexaFit);
    });

    test('should_remember_seen_tutorials_after_an_app_restart', () async {
      // Arrange
      api.givenAFreshInstall();
      await api.givenTheTutorialWasSeen(HexaModes.hexaLine);

      // Act
      await api.whenTheAppRestarts();

      // Assert
      await api.thenTheTutorialWasSeen(HexaModes.hexaLine);
      await api.thenTheTutorialWasNotSeen(HexaModes.hexaMerge);
    });
  });
}
