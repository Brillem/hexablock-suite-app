import 'package:flutter_test/flutter_test.dart';

import '../../_support/apis/tutorial_test_api.dart';

void main() {
  group('TutorialOverlay', () {
    testWidgets('should_show_the_cue_word_and_the_skip_link_when_shown', (
      tester,
    ) async {
      // Arrange
      final api = await TutorialTestApi(tester).givenOverlay(
        from: const Offset(80, 700),
        to: const Offset(200, 300),
        cue: 'DRAG',
      );

      // Assert
      api
        ..thenShowsText('DRAG')
        ..thenShowsText('SKIP TUTORIAL');
    });

    testWidgets(
      'should_move_the_hand_from_the_start_to_the_target_when_the_loop_plays',
      (tester) async {
        // Arrange
        final api = await TutorialTestApi(
          tester,
        ).givenOverlay(from: const Offset(80, 700), to: const Offset(200, 300));

        // Act / Assert: 16% of the loop holds at the start, 68% reaches the end.
        await api.whenLoopReaches(0.16 - 100 / 2400);
        api.thenHandIsNear(const Offset(80, 700));
        await api.whenLoopReaches(0.68 - 0.16);
        api.thenHandIsNear(const Offset(200, 300));
      },
    );

    testWidgets('should_report_the_skip_when_the_skip_link_is_tapped', (
      tester,
    ) async {
      // Arrange
      final api = await TutorialTestApi(
        tester,
      ).givenOverlay(from: const Offset(80, 700), to: const Offset(200, 300));

      // Act
      await api.whenSkipTapped();

      // Assert
      api.thenSkipCount(1);
    });

    testWidgets('should_let_touches_reach_the_game_when_the_guide_is_drawn', (
      tester,
    ) async {
      // Arrange
      final api = await TutorialTestApi(
        tester,
      ).givenOverlay(from: const Offset(80, 700), to: const Offset(200, 300));

      // Assert
      api.thenTouchesPassThrough();
    });

    testWidgets('should_keep_the_hand_on_the_target_when_it_shows_a_tap', (
      tester,
    ) async {
      // Arrange
      final api = await TutorialTestApi(
        tester,
      ).givenOverlay(from: const Offset(300, 700), to: const Offset(300, 700));

      // Act / Assert
      for (final fraction in [0.1, 0.25, 0.25]) {
        await api.whenLoopReaches(fraction);
        api.thenHandIsWithin(const Offset(300, 700), 6);
      }
    });
  });
}
