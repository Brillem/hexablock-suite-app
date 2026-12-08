import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../_support/apis/hexa_suite_test_api.dart';

void main() {
  group('ListLevelsUseCase', () {
    test(
      'should_lock_every_level_after_the_first_when_nothing_is_won',
      () async {
        // Given
        final api = HexaSuiteTestApi();

        // When
        await api.whenTheLevelsAreListed(HexaModes.hexaFit);

        // Then
        api.thenOnlyTheFirstLevelIsOpen();
      },
    );

    test(
      'should_unlock_the_next_level_and_show_stars_when_a_level_is_won',
      () async {
        // Given
        final api = await HexaSuiteTestApi().givenTheFitDominoLevelInProgress();
        await api.whenTheDominoIsPlacedAfterSeconds(5);

        // When
        await api.whenTheLevelsAreListed(HexaModes.hexaFit);

        // Then
        api.thenTheFirstLevelIsDoneWithStarsAndTheNextIsOpen(3);
      },
    );
  });
}
