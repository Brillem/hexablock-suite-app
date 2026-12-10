import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/aspects/authenticated_command_authorization.dart';
import 'package:hexablock_suite/application/dtos/auth_dtos.dart';

import '../fakes/in_memory_auth_repository.dart';

/// Testing API driving [AuthenticatedCommandAuthorization].
final class AuthenticatedCommandAuthorizationTestApi {
  final InMemoryAuthRepository _repository = InMemoryAuthRepository();
  late final AuthenticatedCommandAuthorization<String> _sut =
      AuthenticatedCommandAuthorization<String>(_repository);

  Object? _capturedError;

  // --- GIVEN ---

  AuthenticatedCommandAuthorizationTestApi givenGuestPlayer() {
    _repository.logout();
    return this;
  }

  Future<AuthenticatedCommandAuthorizationTestApi> givenAuthenticatedPlayer(
    AuthSessionDto session,
  ) async {
    _repository.stubSuccessSession(session);
    await _repository.login(
      AuthCredentialsDto(username: session.username, password: 'seeded-pass'),
    );
    return this;
  }

  // --- WHEN ---

  Future<AuthenticatedCommandAuthorizationTestApi> whenCommandIsAuthorized(
    String command,
  ) async {
    _capturedError = null;
    try {
      await _sut.authorize(command);
    } catch (error) {
      _capturedError = error;
    }
    return this;
  }

  // --- THEN ---

  void thenAuthorizationSucceeded() {
    expect(_capturedError, isNull);
  }

  void thenAuthorizationWasDeniedAsUnauthenticated() {
    expect(_capturedError, isA<UnauthenticatedCommandException>());
  }
}
