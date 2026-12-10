import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/dtos/auth_dtos.dart';

import '../_support/apis/auth_use_cases_test_api.dart';
import '../_support/mothers/auth_mother.dart';

void main() {
  group('LoginUseCase', () {
    test('should_return_active_session_when_login_succeeds', () async {
      // Arrange
      final expectedSession = AuthMother.activeSession();
      final api = AuthUseCasesTestApi().givenRepositoryReturnsSession(
        expectedSession,
      );

      // Act
      await api.whenLoginIsExecuted(AuthMother.validCredentials());

      // Assert
      api.thenAuthSucceededWithSession(expectedSession);
    });

    test('should_return_validation_error_without_calling_repository_when_login_password_is_empty', () async {
      // Arrange
      final api = AuthUseCasesTestApi().givenGuestState();

      // Act
      await api.whenLoginIsExecuted(AuthMother.blankPasswordCredentials());

      // Assert
      api
        ..thenAuthFailedWithCode(AuthFailureCode.validationError)
        ..thenRepositoryWasNotCalled();
    });

    test('should_propagate_invalid_credentials_failure_when_repository_rejects_login', () async {
      // Arrange
      final api = AuthUseCasesTestApi().givenRepositoryRejectsLoginWith(
        AuthFailure.invalidCredentials(),
      );

      // Act
      await api.whenLoginIsExecuted(AuthMother.validCredentials());

      // Assert
      api.thenAuthFailedWithCode(AuthFailureCode.invalidCredentials);
    });
  });
}
