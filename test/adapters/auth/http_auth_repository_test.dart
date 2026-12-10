import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/dtos/auth_dtos.dart';

import '../../_support/apis/http_auth_repository_test_api.dart';
import '../../_support/mothers/auth_mother.dart';

void main() {
  group('HttpAuthRepository and AuthMapper', () {
    test('should_register_and_persist_jwt_token_when_backend_returns_201_auth_response', () async {
      // Arrange
      final jwt = AuthMother.validJwt(role: 'player');
      final credentials = AuthMother.validCredentials();
      final api = HttpAuthRepositoryTestApi().givenBackendRespondsJson(
        statusCode: 201,
        payload: AuthMother.backendAuthResponse(token: jwt),
      );

      // Act
      await api.whenRegisterIsCalled(credentials);

      // Assert
      api
        ..thenSucceededWithSessionAndPersistedToken(
          expectedToken: jwt,
          expectedUsername: AuthMother.sampleUsername,
          expectedRole: 'player',
          expectedUserId: AuthMother.sampleUserId,
        )
        ..thenOutboundPostMatched(
          expectedPath: '/auth/register',
          expectedCredentials: credentials,
        );
    });

    test('should_login_and_persist_jwt_token_when_backend_returns_200_auth_response', () async {
      // Arrange
      final jwt = AuthMother.validJwt(role: 'admin');
      final credentials = AuthMother.validCredentials();
      final api = HttpAuthRepositoryTestApi().givenBackendRespondsJson(
        statusCode: 200,
        payload: AuthMother.backendAuthResponse(token: jwt),
      );

      // Act
      await api.whenLoginIsCalled(credentials);

      // Assert
      api
        ..thenSucceededWithSessionAndPersistedToken(
          expectedToken: jwt,
          expectedUsername: AuthMother.sampleUsername,
          expectedRole: 'admin',
          expectedUserId: AuthMother.sampleUserId,
        )
        ..thenOutboundPostMatched(
          expectedPath: '/auth/login',
          expectedCredentials: credentials,
        );
    });

    test('should_map_401_response_to_invalid_credentials_failure_when_login_is_rejected', () async {
      // Arrange
      final api = HttpAuthRepositoryTestApi().givenBackendRespondsError(
        statusCode: 401,
        rawJson: AuthMother.invalidCredentialsErrorJson(),
      );

      // Act
      await api.whenLoginIsCalled(AuthMother.validCredentials());

      // Assert
      api.thenFailedWith(
        expectedCode: AuthFailureCode.invalidCredentials,
        expectedMessageContains: 'Wrong username or password.',
      );
    });

    test('should_map_409_response_to_username_taken_failure_when_register_conflicts', () async {
      // Arrange
      final api = HttpAuthRepositoryTestApi().givenBackendRespondsError(
        statusCode: 409,
        rawJson: AuthMother.usernameTakenErrorJson(),
      );

      // Act
      await api.whenRegisterIsCalled(AuthMother.validCredentials());

      // Assert
      api.thenFailedWith(
        expectedCode: AuthFailureCode.usernameTaken,
        expectedMessageContains: 'already taken',
      );
    });

    test('should_map_400_and_422_responses_to_validation_error_with_detail_message_when_payload_is_invalid', () async {
      // Arrange
      final api400 = HttpAuthRepositoryTestApi().givenBackendRespondsError(
        statusCode: 400,
        rawJson: AuthMother.validationErrorJson(),
      );
      final api422 = HttpAuthRepositoryTestApi().givenBackendRespondsError(
        statusCode: 422,
        rawJson: AuthMother.validationErrorJson(),
      );

      // Act
      await api400.whenRegisterIsCalled(AuthMother.validCredentials());
      await api422.whenLoginIsCalled(AuthMother.validCredentials());

      // Assert
      api400.thenFailedWith(
        expectedCode: AuthFailureCode.validationError,
        expectedMessageContains: 'Must be at least 8 characters.',
      );
      api422.thenFailedWith(
        expectedCode: AuthFailureCode.validationError,
        expectedMessageContains: 'Must be at least 8 characters.',
      );
    });

    test(
      'should_map_socket_failure_to_network_error_when_backend_is_unreachable',
      () async {
        // Arrange
        final api = HttpAuthRepositoryTestApi().givenNetworkIsUnreachable();

        // Act
        await api.whenLoginIsCalled(AuthMother.validCredentials());

        // Assert
        api.thenFailedWith(expectedCode: AuthFailureCode.networkError);
      },
    );

    test('should_delete_persisted_token_when_logout_is_called', () async {
      // Arrange
      final api = await HttpAuthRepositoryTestApi().givenPersistedToken(
        AuthMother.validJwt(),
      );

      // Act
      await api.whenLogoutIsCalled();

      // Assert
      api.thenTokenWasClearedFromStorage();
    });

    test(
      'should_decode_jwt_claims_and_restore_session_when_valid_token_is_stored',
      () async {
        // Arrange
        final jwt = AuthMother.validJwt(
          sub: 'usr_42',
          username: 'arcade_hero',
          role: 'admin',
        );
        final api = await HttpAuthRepositoryTestApi().givenPersistedToken(jwt);

        // Act
        await api.whenSessionIsRestored();

        // Assert
        api.thenRestoredSessionMatched(
          expectedToken: jwt,
          expectedUsername: 'arcade_hero',
          expectedRole: 'admin',
          expectedUserId: 'usr_42',
        );
      },
    );

    test(
      'should_discard_and_clear_token_when_persisted_jwt_is_expired',
      () async {
        // Arrange
        final expiredJwt = AuthMother.expiredJwt();
        final api = await HttpAuthRepositoryTestApi().givenPersistedToken(
          expiredJwt,
        );

        // Act
        await api.whenSessionIsRestored();

        // Assert
        api.thenNoSessionWasRestoredAndTokenWasCleared();
      },
    );

    test('should_return_null_when_no_token_is_persisted', () async {
      // Arrange
      final api = HttpAuthRepositoryTestApi().givenNoPersistedToken();

      // Act
      await api.whenSessionIsRestored();

      // Assert
      api.thenNoSessionWasRestoredAndTokenWasCleared();
    });

    test('should_restore_persisted_username_and_role_after_cold_restart_when_jwt_omits_username_claim', () async {
      // Arrange
      final jwtWithoutUsername = AuthMother.backendJwtWithoutUsername(
        sub: 'usr_admin_99',
        role: 'admin',
      );
      final api = HttpAuthRepositoryTestApi().givenBackendRespondsJson(
        statusCode: 200,
        payload: AuthMother.backendAuthResponse(
          token: jwtWithoutUsername,
          userId: 'usr_admin_99',
          username: 'andres_admin',
        ),
      );

      // Act
      await api.whenLoginIsCalled(
        AuthMother.validCredentials(username: 'andres_admin'),
      );
      await api.whenAppRestartsAndRestoresSession();

      // Assert
      api.thenRestoredSessionMatched(
        expectedToken: jwtWithoutUsername,
        expectedUsername: 'andres_admin',
        expectedRole: 'admin',
        expectedUserId: 'usr_admin_99',
      );
    });

    test(
      'should_clear_persisted_username_alongside_token_when_logout_is_called',
      () async {
        // Arrange
        final api = await HttpAuthRepositoryTestApi().givenPersistedToken(
          AuthMother.backendJwtWithoutUsername(),
          persistedUsername: 'andres_admin',
        );

        // Act
        await api.whenLogoutIsCalled();

        // Assert
        api.thenTokenWasClearedFromStorage();
      },
    );

    test('should_clear_persisted_username_alongside_expired_token_when_restore_session_runs', () async {
      // Arrange
      final api = await HttpAuthRepositoryTestApi().givenPersistedToken(
        AuthMother.expiredJwt(),
        persistedUsername: 'andres_admin',
      );

      // Act
      await api.whenSessionIsRestored();

      // Assert
      api.thenNoSessionWasRestoredAndTokenWasCleared();
    });

    test(
      'should_restore_persisted_username_and_role_after_cold_restart_when_jwt_omits_username_claim',
      () async {
        // Arrange
        final jwtWithoutUsername = AuthMother.backendJwtWithoutUsername(
          sub: 'usr_admin_99',
          role: 'admin',
        );
        final api = HttpAuthRepositoryTestApi().givenBackendRespondsJson(
          statusCode: 200,
          payload: AuthMother.backendAuthResponse(
            token: jwtWithoutUsername,
            userId: 'usr_admin_99',
            username: 'andres_admin',
          ),
        );

        // Act
        await api.whenLoginIsCalled(
          AuthMother.validCredentials(username: 'andres_admin'),
        );
        await api.whenAppRestartsAndRestoresSession();

        // Assert
        api.thenRestoredSessionMatched(
          expectedToken: jwtWithoutUsername,
          expectedUsername: 'andres_admin',
          expectedRole: 'admin',
          expectedUserId: 'usr_admin_99',
        );
      },
    );

    test(
      'should_clear_persisted_username_alongside_token_when_logout_is_called',
      () async {
        // Arrange
        final api = await HttpAuthRepositoryTestApi().givenPersistedToken(
          AuthMother.backendJwtWithoutUsername(),
          persistedUsername: 'andres_admin',
        );

        // Act
        await api.whenLogoutIsCalled();

        // Assert
        api.thenTokenWasClearedFromStorage();
      },
    );

    test(
      'should_clear_persisted_username_alongside_expired_token_when_restore_session_runs',
      () async {
        // Arrange
        final api = await HttpAuthRepositoryTestApi().givenPersistedToken(
          AuthMother.expiredJwt(),
          persistedUsername: 'andres_admin',
        );

        // Act
        await api.whenSessionIsRestored();

        // Assert
        api.thenNoSessionWasRestoredAndTokenWasCleared();
      },
    );
  });
}
