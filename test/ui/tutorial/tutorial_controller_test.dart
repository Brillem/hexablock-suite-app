import 'package:flutter_test/flutter_test.dart';

import '../../_support/apis/tutorial_test_api.dart';

void main() {
  group('TutorialController', () {
    test(
      'should_show_the_tutorial_when_its_mode_is_played_for_the_first_time',
      () async {
        // Arrange
        final api = await TutorialTestApi(null).givenGameStarted('lines');
        addTearDown(api.dispose);

        // Assert
        api.thenIsVisible(true);
      },
    );

    test('should_not_show_the_tutorial_when_it_was_already_seen', () async {
      // Arrange
      final api = TutorialTestApi(null);
      await api.givenAlreadySeen('lines');
      await api.givenGameStarted('lines');
      addTearDown(api.dispose);

      // Assert
      api
        ..thenIsVisible(false)
        ..thenCanReplay(true);
    });

    test('should_not_show_anything_when_the_game_has_no_tutorial', () async {
      // Arrange
      final api = await TutorialTestApi(null).givenGameStarted(null);
      addTearDown(api.dispose);

      // Assert
      api
        ..thenIsVisible(false)
        ..thenCanReplay(false);
    });

    test(
      'should_hide_and_mark_seen_when_the_player_makes_the_first_move',
      () async {
        // Arrange
        final api = await TutorialTestApi(null).givenGameStarted('sort-1');
        addTearDown(api.dispose);

        // Act
        await api.whenMovesBecome(1);

        // Assert
        api.thenIsVisible(false);
        await api.thenIsMarkedSeen('sort-1', true);
      },
    );

    test('should_hide_and_mark_seen_when_the_player_skips_it', () async {
      // Arrange
      final api = await TutorialTestApi(null).givenGameStarted('fit-1');
      addTearDown(api.dispose);

      // Act
      await api.whenSkipped();

      // Assert
      api.thenIsVisible(false);
      await api.thenIsMarkedSeen('fit-1', true);
    });

    test(
      'should_show_it_again_until_the_next_move_when_replayed_from_pause',
      () async {
        // Arrange
        final api = TutorialTestApi(null);
        await api.givenAlreadySeen('merge');
        await api.givenGameStarted('merge', moves: 4);
        addTearDown(api.dispose);

        // Act
        await api.whenReplayed(moves: 4);

        // Assert
        api.thenIsVisible(true);
        await api.whenMovesBecome(5);
        api.thenIsVisible(false);
      },
    );

    test(
      'should_stay_on_screen_when_a_move_does_not_do_the_target_event',
      () async {
        // Arrange
        final api = await TutorialTestApi(null).givenGameStarted('lines');
        addTearDown(api.dispose);

        // Act
        await api.whenMovesBecome(1, completed: false);

        // Assert
        api.thenIsVisible(true);
        await api.thenIsMarkedSeen('lines', false);
      },
    );

    test('should_end_when_a_later_move_does_the_target_event', () async {
      // Arrange
      final api = await TutorialTestApi(null).givenGameStarted('lines');
      addTearDown(api.dispose);
      await api.whenMovesBecome(1, completed: false);

      // Act
      await api.whenMovesBecome(2);

      // Assert
      api.thenIsVisible(false);
      await api.thenIsMarkedSeen('lines', true);
    });
  });
}
