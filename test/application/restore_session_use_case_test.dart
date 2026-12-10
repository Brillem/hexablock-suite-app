import 'package:flutter_test/flutter_test.dart';

import '../_support/apis/auth_use_cases_test_api.dart';
import '../_support/mothers/auth_mother.dart';

void main() {
  group('RestoreSessionUseCase', () {
    test('should_return_persisted_session_when_restore_session_finds_active_session', () async {
      // Arrange
      final expectedSession = AuthMother.activeSession();
      final api = await AuthUseCasesTestApi().givenSignedInSession(
        expectedSession,
      );

      // Act
      await api.whenSessionIsRestored();

      // Assert
      api.thenRestoredSessionEquals(expectedSession);
    });

    test(
      'should_return_null_when_restore_session_runs_for_guest_player',
      () async {
        // Arrange
        final api = AuthUseCasesTestApi().givenGuestState();

        // Act
        await api.whenSessionIsRestored();

        // Assert
        api.thenRestoredSessionEquals(null);
      },
    );
  });
}
