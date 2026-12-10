import 'package:hexablock_suite/application/dtos/auth_dtos.dart';
import 'package:hexablock_suite/application/ports/i_auth_repository.dart';
import 'package:hexablock_suite/domain/core/either.dart';

/// Deterministic in-memory [IAuthRepository] fake for use-case and widget tests.
final class InMemoryAuthRepository implements IAuthRepository {
  InMemoryAuthRepository({AuthSessionDto? initialSession})
    : _activeSession = initialSession;

  AuthSessionDto? _activeSession;
  AuthFailure? _nextRegisterFailure;
  AuthFailure? _nextLoginFailure;
  AuthSessionDto? _nextSuccessSession;

  int registerCallCount = 0;
  int loginCallCount = 0;
  int logoutCallCount = 0;
  AuthCredentialsDto? lastSubmittedCredentials;

  AuthSessionDto? get activeSession => _activeSession;

  void stubSuccessSession(AuthSessionDto session) {
    _nextSuccessSession = session;
    _nextRegisterFailure = null;
    _nextLoginFailure = null;
  }

  void stubRegisterFailure(AuthFailure failure) {
    _nextRegisterFailure = failure;
  }

  void stubLoginFailure(AuthFailure failure) {
    _nextLoginFailure = failure;
  }

  @override
  Future<Either<AuthFailure, AuthSessionDto>> register(
    AuthCredentialsDto credentials,
  ) async {
    registerCallCount++;
    lastSubmittedCredentials = credentials;
    if (_nextRegisterFailure != null) {
      return Left(_nextRegisterFailure!);
    }
    final session =
        _nextSuccessSession ??
        AuthSessionDto(
          token: 'in-memory-token',
          username: credentials.username,
          role: 'player',
          userId: 'user-1',
        );
    _activeSession = session;
    return Right(session);
  }

  @override
  Future<Either<AuthFailure, AuthSessionDto>> login(
    AuthCredentialsDto credentials,
  ) async {
    loginCallCount++;
    lastSubmittedCredentials = credentials;
    if (_nextLoginFailure != null) {
      return Left(_nextLoginFailure!);
    }
    final session =
        _nextSuccessSession ??
        AuthSessionDto(
          token: 'in-memory-token',
          username: credentials.username,
          role: 'player',
          userId: 'user-1',
        );
    _activeSession = session;
    return Right(session);
  }

  @override
  Future<void> logout() async {
    logoutCallCount++;
    _activeSession = null;
  }

  @override
  Future<AuthSessionDto?> restoreSession() async => _activeSession;
}
