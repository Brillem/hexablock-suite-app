import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/dtos/leaderboard_dtos.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../_support/apis/leaderboard_screen_test_api.dart';
import '../_support/mothers/auth_mother.dart';
import '../_support/mothers/leaderboard_mother.dart';

void main() {
  group('LeaderboardScreen', () {
    testWidgets(
      'should_show_sign_in_prompt_and_button_when_opened_by_guest_player',
      (tester) async {
        // Arrange
        final api = await LeaderboardScreenTestApi(tester)
            .givenGuestLeaderboardScreen();
        addTearDown(api.dispose);

        // Act
        await api.whenScreenLoads();

        // Assert
        api
          ..thenSignInPromptAndButtonAreVisible()
          ..thenOwnRowIsAbsent();
      },
    );

    testWidgets(
      'should_show_podium_and_pin_own_row_until_a_board_without_the_player_is_selected',
      (tester) async {
        // Arrange
        final api = await LeaderboardScreenTestApi(tester)
            .givenSignedInLeaderboardScreen(
              session: AuthMother.activeSession(username: 'retro_player'),
              pagesByMode: <HexaModes, LeaderboardPageDto>{
                HexaModes.hexaLine: LeaderboardMother.linesPage(),
                HexaModes.hexaFit: LeaderboardMother.fitPage(levelId: 1),
              },
            );
        addTearDown(api.dispose);

        // Assert the player is pinned on Lines
        api
          ..thenPodiumIsVisible()
          ..thenOwnRowIsPinned('YOU · retro_player');

        // Act
        await api.whenModeIsSelected(HexaModes.hexaFit);

        // Assert
        api.thenOwnRowIsAbsent();
      },
    );

    testWidgets(
      'should_render_lines_scores_and_show_level_selector_with_stars_when_switching_to_fit',
      (tester) async {
        // Arrange
        final api = await LeaderboardScreenTestApi(tester)
            .givenSignedInLeaderboardScreen(
              session: AuthMother.activeSession(username: 'retro_player'),
              pagesByMode: <HexaModes, LeaderboardPageDto>{
                HexaModes.hexaLine: LeaderboardMother.linesPage(),
                HexaModes.hexaFit: LeaderboardMother.fitPage(levelId: 1),
              },
            );
        addTearDown(api.dispose);

        // Assert initial Lines view
        api
          ..thenLevelSelectorIsHidden()
          ..thenRowDisplaysUsernameAndText(
            rank: 1,
            expectedUsername: 'arcade_ace',
            expectedMetricText: '5400 PTS',
          )
          ..thenRowDisplaysUsernameAndText(
            rank: 2,
            expectedUsername: 'retro_player',
            expectedMetricText: '3100 PTS',
          );

        // Act
        await api.whenModeIsSelected(HexaModes.hexaFit);

        // Assert Fit view
        api
          ..thenLevelSelectorIsVisible()
          ..thenRowDisplaysUsernameAndText(
            rank: 1,
            expectedUsername: 'fit_master',
          )
          ..thenRowDisplaysStarIcons(rank: 1);
      },
    );

    testWidgets(
      'should_show_empty_state_when_backend_returns_no_leaderboard_items',
      (tester) async {
        // Arrange
        final api = await LeaderboardScreenTestApi(tester)
            .givenSignedInLeaderboardScreen(
              session: AuthMother.activeSession(),
              pagesByMode: <HexaModes, LeaderboardPageDto>{
                HexaModes.hexaLine: LeaderboardMother.emptyPage(),
              },
            );
        addTearDown(api.dispose);

        // Act
        await api.whenScreenLoads();

        // Assert
        api.thenEmptyStateIsVisible();
      },
    );

    testWidgets(
      'should_display_error_panel_and_recover_when_retry_succeeds_after_network_error',
      (tester) async {
        // Arrange
        final api = await LeaderboardScreenTestApi(tester)
            .givenSignedInLeaderboardScreen(
              session: AuthMother.activeSession(),
              failure: LeaderboardFailure.networkError(),
            );
        addTearDown(api.dispose);

        // Assert initial network error
        api.thenErrorPanelWithRetryIsVisible();

        // Act
        await api.whenRetryIsTappedAfterRecovery(
          mode: HexaModes.hexaLine,
          recoveredPage: LeaderboardMother.linesPage(),
        );

        // Assert recovered rows
        api.thenRowDisplaysUsernameAndText(
          rank: 1,
          expectedUsername: 'arcade_ace',
          expectedMetricText: '5400 PTS',
        );
      },
    );
  });
}
