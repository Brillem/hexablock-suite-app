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
}
