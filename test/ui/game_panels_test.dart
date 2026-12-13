import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/ui/game/game_end_panels.dart';

import '../_support/apis/game_panels_test_api.dart';

void main() {
  group('PauseMenu', () {
    testWidgets('should_show_paused_title_with_mode_and_score_when_opened', (
      tester,
    ) async {
      // Arrange
      final api = await GamePanelsTestApi(tester).givenPauseMenu();
      addTearDown(api.dispose);

      // Assert
      api
        ..thenShowsText('PAUSED')
        ..thenShowsText('HEXA LINES · SCORE 360')
        ..thenShowsText('RESUME')
        ..thenShowsText('RESTART')
        ..thenShowsText('TUTORIAL')
        ..thenShowsText('QUIT TO MENU');
    });

    testWidgets('should_report_each_choice_when_its_row_is_tapped', (
      tester,
    ) async {
      // Arrange
      final api = await GamePanelsTestApi(tester).givenPauseMenu();
      addTearDown(api.dispose);

      // Act
      await api.whenTapped('pause-resume');
      await api.whenTapped('pause-restart');
      await api.whenTapped('pause-tutorial');
      await api.whenTapped('pause-quit');

      // Assert
      api.thenTapsWere(['resume', 'restart', 'tutorial', 'quit']);
    });

    testWidgets('should_toggle_sound_switch_between_on_and_off_when_tapped', (
      tester,
    ) async {
      // Arrange
      final api = await GamePanelsTestApi(tester).givenPauseMenu();
      addTearDown(api.dispose);
      api.thenShowsText('ON');

      // Act
      await api.whenTapped('pause-sound');

      // Assert
      api
        ..thenSoundIsMuted(true)
        ..thenShowsText('OFF')
        ..thenHidesText('ON');
    });

    testWidgets('should_ignore_tutorial_when_the_game_has_no_tutorial', (
      tester,
    ) async {
      // Arrange
      final api = await GamePanelsTestApi(tester)
          .givenPauseMenu(hasTutorial: false);
      addTearDown(api.dispose);

      // Act
      await api.whenTapped('pause-tutorial');

      // Assert
      api.thenTapsWere([]);
    });
  });

  group('RestartConfirm', () {
    testWidgets('should_show_the_score_that_would_be_lost', (tester) async {
      // Arrange
      final api = await GamePanelsTestApi(tester)
          .givenRestartConfirm(score: 360);
      addTearDown(api.dispose);

      // Assert
      api
        ..thenShowsText('RESTART?')
        ..thenShowsText('You will lose this run.\nScore so far: 360');
    });

    testWidgets('should_report_cancel_and_confirm_when_tapped', (tester) async {
      // Arrange
      final api = await GamePanelsTestApi(tester).givenRestartConfirm();
      addTearDown(api.dispose);

      // Act
      await api.whenTapped('restart-cancel');
      await api.whenTapped('restart-confirm-button');

      // Assert
      api.thenTapsWere(['cancel', 'confirm']);
    });
  });

  group('WinPanel', () {
    testWidgets('should_show_stars_score_new_best_and_stats_when_won', (
      tester,
    ) async {
      // Arrange
      final api = await GamePanelsTestApi(tester)
          .givenWinPanel(score: 1240, newBest: true, stars: 2);
      addTearDown(api.dispose);

      // Assert
      api
        ..thenShowsText('WIN!')
        ..thenShowsText('LEVEL 6')
        ..thenShowsText('1,240')
        ..thenShows('end-new-best')
        ..thenSemanticsLabel('2 of 3 stars')
        ..thenShowsText('MOVES')
        ..thenShowsText('0:24');
    });

    testWidgets('should_hide_new_best_and_stars_when_not_applicable', (
      tester,
    ) async {
      // Arrange
      final api = await GamePanelsTestApi(tester).givenWinPanel();
      addTearDown(api.dispose);

      // Assert
      api
        ..thenHides('end-new-best')
        ..thenHides('win-stars');
    });

    testWidgets('should_report_next_replay_and_back_when_tapped', (
      tester,
    ) async {
      // Arrange
      final api = await GamePanelsTestApi(tester).givenWinPanel();
      addTearDown(api.dispose);

      // Act
      await api.whenTapped('win-next');
      await api.whenTapped('win-replay');
      await api.whenTapped('win-back');

      // Assert
      api.thenTapsWere(['next', 'replay', 'back']);
    });

    testWidgets('should_hide_next_level_when_there_is_none', (tester) async {
      // Arrange
      final api = await GamePanelsTestApi(tester)
          .givenWinPanel(withNext: false);
      addTearDown(api.dispose);

      // Assert
      api.thenHides('win-next');
    });
  });

  group('DefeatPanel', () {
    testWidgets('should_show_reason_final_score_and_previous_best', (
      tester,
    ) async {
      // Arrange
      final api = await GamePanelsTestApi(tester)
          .givenDefeatPanel(score: 1480, newBest: true);
      addTearDown(api.dispose);

      // Assert
      api
        ..thenShowsText('BUST!')
        ..thenShowsText('No piece fits on the board.')
        ..thenShowsText('FINAL SCORE')
        ..thenShowsText('1,480')
        ..thenShows('end-new-best')
        ..thenShowsText('PREVIOUS BEST');
    });

    testWidgets('should_hide_new_best_when_score_did_not_beat_it', (
      tester,
    ) async {
      // Arrange
      final api = await GamePanelsTestApi(tester).givenDefeatPanel();
      addTearDown(api.dispose);

      // Assert
      api.thenHides('end-new-best');
    });

    testWidgets('should_report_play_again_and_back_when_tapped', (
      tester,
    ) async {
      // Arrange
      final api = await GamePanelsTestApi(tester).givenDefeatPanel();
      addTearDown(api.dispose);

      // Act
      await api.whenTapped('defeat-play-again');
      await api.whenTapped('defeat-back');

      // Assert
      api.thenTapsWere(['playAgain', 'back']);
    });
  });

  group('formatScore', () {
    test('should_group_thousands_with_commas', () {
      expect(formatScore(0), '0');
      expect(formatScore(360), '360');
      expect(formatScore(1480), '1,480');
      expect(formatScore(1234567), '1,234,567');
    });

    testWidgets(
      'should_announce_the_goal_and_keep_playing_when_merge_reaches_it',
      (tester) async {
        // Given
        final api = GamePanelsTestApi(tester);
        addTearDown(api.dispose);
        await api.givenGoalReachedPanel(value: 256);

        // When
        await api.whenTapped('goal-keep-playing');

        // Then
        api
          ..thenShowsText('GOAL REACHED!')
          ..thenShowsText('256')
          ..thenTapsWere(['keepPlaying']);
      },
    );
  });
}
