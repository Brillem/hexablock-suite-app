import 'package:flutter_test/flutter_test.dart';

import '../_support/apis/hexa_suite_test_api.dart';

void main() {
  group('RedoMoveUseCase', () {
    test('should_place_the_undone_piece_again_when_fit_redoes', () async {
      // Given
      final api = await HexaSuiteTestApi()
          .givenTheFitTwoDominoLevelInProgress();
      await api.whenTheFirstDominoIsPlacedAtTheStart();
      await api.whenThePlayerUndoes();

      // When
      await api.whenThePlayerRedoes();

      // Then
      api.thenTheUndoneMoveIsBackCoveringCells(2);
    });

    test('should_reject_redo_when_merge_has_undone_its_move', () async {
      // Given
      final api = await HexaSuiteTestApi().givenAMergeGameInProgress();
      await api.whenATileSlides();
      await api.whenThePlayerUndoes();

      // When
      await api.whenThePlayerRedoes();

      // Then
      api.thenTheMoveIsRejectedWith('There is no move to redo');
    });

    test('should_reject_redo_when_nothing_was_undone', () async {
      // Given
      final api = await HexaSuiteTestApi()
          .givenTheFitTwoDominoLevelInProgress();
      await api.whenTheFirstDominoIsPlacedAtTheStart();

      // When
      await api.whenThePlayerRedoes();

      // Then
      api.thenTheMoveIsRejectedWith('There is no move to redo');
    });
  });
}
