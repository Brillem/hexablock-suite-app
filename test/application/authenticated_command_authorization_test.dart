import 'package:flutter_test/flutter_test.dart';

import '../_support/apis/authenticated_command_authorization_test_api.dart';
import '../_support/mothers/auth_mother.dart';

void main() {
  group('AuthenticatedCommandAuthorization', () {
    test('should_authorize_command_when_player_has_active_session', () async {
      // Arrange
      final api = await AuthenticatedCommandAuthorizationTestApi()
          .givenAuthenticatedPlayer(AuthMother.activeSession());

      // Act
      await api.whenCommandIsAuthorized('SyncProgressCommand');

      // Assert
      api.thenAuthorizationSucceeded();
    });

    test('should_throw_unauthenticated_exception_when_guest_invokes_protected_command', () async {
      // Arrange
      final api = AuthenticatedCommandAuthorizationTestApi().givenGuestPlayer();

      // Act
      await api.whenCommandIsAuthorized('SyncProgressCommand');

      // Assert
      api.thenAuthorizationWasDeniedAsUnauthenticated();
    });
  });
}
