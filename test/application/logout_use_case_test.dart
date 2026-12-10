import 'package:flutter_test/flutter_test.dart';

import '../_support/apis/auth_use_cases_test_api.dart';
import '../_support/mothers/auth_mother.dart';

void main() {
  group('LogoutUseCase', () {
    test('should_clear_active_session_when_logout_is_executed', () async {
      // Arrange
      final api = await AuthUseCasesTestApi().givenSignedInSession(
        AuthMother.activeSession(),
      );

      // Act
      await api.whenLogoutIsExecuted();

      // Assert
      api.thenSessionWasCleared();
    });
  });
}
