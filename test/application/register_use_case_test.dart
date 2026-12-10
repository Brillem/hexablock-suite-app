import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/dtos/auth_dtos.dart';

import '../_support/apis/auth_use_cases_test_api.dart';
import '../_support/mothers/auth_mother.dart';

void main() {
  group('RegisterUseCase', () {
    test(
      'should_return_active_session_and_trim_username_when_register_succeeds',
      () async {
        // Arrange
        final expectedSession = AuthMother.activeSession();
        final api = AuthUseCasesTestApi().givenRepositoryReturnsSession(
          expectedSession,
        );

        // Act
        await api.whenRegisterIsExecuted(
          AuthMother.validCredentials(username: '  retro_player  '),
        );

        // Assert
        api
          ..thenAuthSucceededWithSession(expectedSession)
          ..thenSubmittedUsernameWasTrimmedTo('retro_player');
      },
    );

    test('should_return_validation_error_without_calling_repository_when_register_username_is_blank', () async {
      // Arrange
      final api = AuthUseCasesTestApi().givenGuestState();

      // Act
      await api.whenRegisterIsExecuted(AuthMother.blankUsernameCredentials());

      // Assert
      api
        ..thenAuthFailedWithCode(AuthFailureCode.validationError)
        ..thenRepositoryWasNotCalled();
    });

    test('should_propagate_username_taken_failure_when_repository_rejects_registration', () async {
      // Arrange
      final api = AuthUseCasesTestApi().givenRepositoryRejectsRegisterWith(
        AuthFailure.usernameTaken(),
      );

      // Act
      await api.whenRegisterIsExecuted(AuthMother.validCredentials());

      // Assert
      api.thenAuthFailedWithCode(AuthFailureCode.usernameTaken);
    });
  });
}
