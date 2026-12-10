import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/dtos/auth_dtos.dart';
import 'package:hexablock_suite/application/use_cases/auth/login_use_case.dart';
import 'package:hexablock_suite/application/use_cases/auth/logout_use_case.dart';
import 'package:hexablock_suite/application/use_cases/auth/register_use_case.dart';
import 'package:hexablock_suite/application/use_cases/auth/restore_session_use_case.dart';
import 'package:hexablock_suite/domain/core/either.dart';

import '../fakes/in_memory_auth_repository.dart';

/// Testing API driving auth application use cases against [InMemoryAuthRepository].
final class AuthUseCasesTestApi {
  final InMemoryAuthRepository _repository = InMemoryAuthRepository();
  late final RegisterUseCase _register = RegisterUseCase(_repository);
  late final LoginUseCase _login = LoginUseCase(_repository);
  late final LogoutUseCase _logout = LogoutUseCase(_repository);
  late final RestoreSessionUseCase _restoreSession = RestoreSessionUseCase(
    _repository,
  );

  Either<AuthFailure, AuthSessionDto>? _authResult;
  AuthSessionDto? _restoredSession;

  // --- GIVEN ---

  AuthUseCasesTestApi givenGuestState() {
    _repository.logout();
    return this;
  }

  AuthUseCasesTestApi givenRepositoryReturnsSession(AuthSessionDto session) {
    _repository.stubSuccessSession(session);
    return this;
  }

  AuthUseCasesTestApi givenRepositoryRejectsRegisterWith(AuthFailure failure) {
    _repository.stubRegisterFailure(failure);
    return this;
  }

  AuthUseCasesTestApi givenRepositoryRejectsLoginWith(AuthFailure failure) {
    _repository.stubLoginFailure(failure);
    return this;
  }

  Future<AuthUseCasesTestApi> givenSignedInSession(
    AuthSessionDto session,
  ) async {
    _repository.stubSuccessSession(session);
    await _repository.login(
      AuthCredentialsDto(username: session.username, password: 'seeded-pass'),
    );
    _repository.loginCallCount = 0;
    return this;
  }

  // --- WHEN ---

  Future<AuthUseCasesTestApi> whenRegisterIsExecuted(
    AuthCredentialsDto credentials,
  ) async {
    _authResult = await _register.execute(credentials);
    return this;
  }

  Future<AuthUseCasesTestApi> whenLoginIsExecuted(
    AuthCredentialsDto credentials,
  ) async {
    _authResult = await _login.execute(credentials);
    return this;
  }

  Future<AuthUseCasesTestApi> whenLogoutIsExecuted() async {
    await _logout.execute();
    return this;
  }

  Future<AuthUseCasesTestApi> whenSessionIsRestored() async {
    _restoredSession = await _restoreSession.execute();
    return this;
  }

  // --- THEN ---

  void thenAuthSucceededWithSession(AuthSessionDto expectedSession) {
    final session = _authResult!.fold(
      (failure) => fail('Expected auth success, got $failure'),
      (session) => session,
    );
    expect(session, expectedSession);
  }

  void thenAuthFailedWithCode(AuthFailureCode expectedCode) {
    final failure = _authResult!.fold(
      (failure) => failure,
      (session) => fail('Expected auth failure $expectedCode, got $session'),
    );
    expect(failure.code, expectedCode);
  }

  void thenRepositoryWasNotCalled() {
    expect(_repository.registerCallCount, 0);
    expect(_repository.loginCallCount, 0);
  }

  void thenSubmittedUsernameWasTrimmedTo(String expectedUsername) {
    expect(_repository.lastSubmittedCredentials?.username, expectedUsername);
  }

  void thenSessionWasCleared() {
    expect(_repository.logoutCallCount, 1);
    expect(_repository.activeSession, isNull);
  }

  void thenRestoredSessionEquals(AuthSessionDto? expectedSession) {
    expect(_restoredSession, expectedSession);
  }
}
