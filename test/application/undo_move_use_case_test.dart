import 'package:flutter_test/flutter_test.dart';

import '../_support/apis/hexa_suite_test_api.dart';

void main() {
  group('UndoMoveUseCase', () {
    test(
      'should_restore_the_board_before_the_slide_when_merge_undoes_once',
      () async {
        // Given
        final api = await HexaSuiteTestApi().givenAMergeGameInProgress();
        await api.whenATileSlides();

        // When
        await api.whenThePlayerUndoes();

        // Then
        api.thenTheBoardMatchesTheStart();
      },
    );

    test('should_reject_undo_when_the_variant_has_no_history', () async {
      // Given
      final api = await HexaSuiteTestApi().givenALinesGameInProgress();
      await api.givenAFirstPiecePlacedInTheCenter();

      // When
      await api.whenThePlayerUndoes();

      // Then
      api.thenTheMoveIsRejectedWith('There is no move to undo');
    });

    test('should_deny_undo_when_the_player_is_not_authorized', () async {
      // Given
      final api = HexaSuiteTestApi().givenUndoIsDeniedToThePlayer();
      await api.givenAMergeGameInProgress();
      await api.whenATileSlides();

      // When
      await api.whenThePlayerUndoes();

      // Then
      api.thenUndoIsDenied();
    });
  });
}
