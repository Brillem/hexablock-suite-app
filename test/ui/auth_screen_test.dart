import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/dtos/auth_dtos.dart';

import '../_support/apis/auth_screen_test_api.dart';
import '../_support/mothers/auth_mother.dart';

void main() {
  group('AuthScreen', () {
    testWidgets(
      'should_render_sign_in_form_and_guest_option_when_opened_without_session',
      (tester) async {
        // Arrange
        final api = await AuthScreenTestApi(tester).givenGuestAuthScreen();
        addTearDown(api.dispose);

        // Act
        await api.whenScreenIsDisplayed();

        // Assert
        api.thenSignInFormIsVisible();
      },
    );

    testWidgets(
      'should_switch_submit_action_to_create_account_when_register_tab_is_tapped',
      (tester) async {
        // Arrange
        final api = await AuthScreenTestApi(tester).givenGuestAuthScreen();
        addTearDown(api.dispose);

        // Act
        await api.whenRegisterTabIsSelected();

        // Assert
        api.thenRegisterActionIsVisible();
      },
    );

    testWidgets(
      'should_display_invalid_credentials_banner_when_sign_in_fails_with_invalid_credentials',
      (tester) async {
        // Arrange
        final api = await AuthScreenTestApi(tester).givenGuestAuthScreen(
          nextLoginFailure: AuthFailure.invalidCredentials(),
        );
        addTearDown(api.dispose);

        // Act
        await api.whenCredentialsAreSubmitted(
          username: AuthMother.sampleUsername,
          password: AuthMother.samplePassword,
        );

        // Assert
        api.thenErrorBannerDisplays('Wrong username or password.');
      },
    );

    testWidgets('should_display_username_taken_banner_when_register_fails', (
      tester,
    ) async {
      // Arrange
      final api = await AuthScreenTestApi(
        tester,
      ).givenGuestAuthScreen(nextRegisterFailure: AuthFailure.usernameTaken());
      addTearDown(api.dispose);
      await api.whenRegisterTabIsSelected();

      // Act
      await api.whenCredentialsAreSubmitted(
        username: AuthMother.sampleUsername,
        password: AuthMother.samplePassword,
      );

      // Assert
      api.thenErrorBannerDisplays('That username is already taken.');
    });

    testWidgets(
      'should_show_star_tally_on_account_panel_when_levels_are_available',
      (tester) async {
        // Arrange
        final api = await AuthScreenTestApi(tester).givenSignedInAuthScreen(
          AuthMother.activeSession(),
          stars: (earned: 12, available: 60),
        );
        addTearDown(api.dispose);

        // Act
        await api.whenScreenIsDisplayed();

        // Assert
        api.thenStarsAreShown('★ 12 / 60');
      },
    );

    testWidgets(
      'should_show_connected_username_and_return_to_sign_in_form_when_signed_in_player_logs_out',
      (tester) async {
        // Arrange
        final session = AuthMother.activeSession(
          username: 'retro_ace',
          role: 'player',
        );
        final api = await AuthScreenTestApi(tester)
            .givenSignedInAuthScreen(session);
        addTearDown(api.dispose);

        // Assert initial authenticated view
        api.thenAuthenticatedStateIsShown(
          expectedUsername: 'retro_ace',
          expectedRole: 'PLAYER',
        );
        api.thenStarsAreHidden();

        // Act
        await api.whenSignOutIsTapped();

        // Assert
        api.thenSignInFormIsVisible();
      },
    );
  });
}
