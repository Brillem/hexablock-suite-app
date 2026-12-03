import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../_support/apis/hexa_suite_test_api.dart';

void main() {
  group('SaveProgressUseCase and LoadProgressUseCase', () {
    test('should_store_three_stars_when_the_fit_level_is_won_within_every_threshold', () async {
      // Given
      final api = await HexaSuiteTestApi().givenTheFitDominoLevelInProgress();
      await api.whenTheDominoIsPlacedAfterSeconds(5);

      // When
      await api.whenProgressIsLoaded(HexaModes.hexaFit);

      // Then
      api.thenTheStoredProgressIsAFitRating(3);
    });

    test('should_store_two_stars_when_the_fit_level_is_won_slowly', () async {
      // Given
      final api = await HexaSuiteTestApi().givenTheFitDominoLevelInProgress();
      await api.whenTheDominoIsPlacedAfterSeconds(25);

      // When
      await api.whenProgressIsLoaded(HexaModes.hexaFit);

      // Then
      api.thenTheStoredProgressIsAFitRating(2);
    });

    test('should_store_nothing_while_the_game_is_still_playing', () async {
      // Given
      final api = await HexaSuiteTestApi().givenALinesGameInProgress();
      await api.givenAFirstPiecePlacedInTheCenter();

      // When
      await api.whenProgressIsLoaded(HexaModes.hexaLine);

      // Then
      api.thenNoProgressIsStored();
    });
  });
}
