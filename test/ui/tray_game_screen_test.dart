import 'package:flutter_test/flutter_test.dart';

import '../_support/apis/tray_game_screen_test_api.dart';

void main() {
  group('TrayGameScreen Sort playback', () {
    testWidgets(
      'should_keep_lower_layer_visible_during_playback_when_mixed_stack_completes_top_ten',
      (tester) async {
        // Given
        final api = await TrayGameScreenTestApi(tester)
            .givenASortLevelWithMixedStackCascade();

        // When
        await api.whenMoveTriggersMixedCompletionAndPlaybackAdvances();

        // Then
        api.thenLowerLayerRemainsVisibleAndCascadesDuringPlayback();
        await api.whenPlaybackFinishes();
        api.thenFinalBoardReflectsCompletedCascade();
      },
    );
  });

  group('TrayGameScreen ghost preview', () {
    testWidgets(
      'should_not_render_next_piece_ghost_when_mouse_remains_over_cell_after_drop',
      (tester) async {
        // Given
        final api = await TrayGameScreenTestApi(tester).givenALinesGame();

        // When
        await api.whenFirstPieceIsDroppedWithMouseAndCursorStaysOver('0,0');

        // Then
        api.thenGhostWasVisibleDuringDragAndClearedAfterDrop();

        // When: user starts dragging the next piece and cancels it.
        await api.whenNextPieceIsDraggedWithMouseOverAndCanceled('1,0');

        // Then
        api.thenNextPieceGhostAppearsOnlyWhileDragging();
      },
    );

    testWidgets(
      'should_render_ghost_only_during_active_drag_when_using_touch_pointer',
      (tester) async {
        // Given
        final api = await TrayGameScreenTestApi(tester).givenALinesGame();

        // When
        await api.whenFirstPieceIsDroppedWithTouchOn('0,0');

        // Then
        api.thenGhostWasVisibleDuringDragAndClearedAfterDrop();
      },
    );
  });
}
