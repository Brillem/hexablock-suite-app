import '../ports/i_auth_repository.dart';
import '../ports/i_command_authorization.dart';

/// Thrown when a protected cloud command is invoked without an active session.
final class UnauthenticatedCommandException implements Exception {
  const UnauthenticatedCommandException([
    this.message = 'Authentication is required to execute this command.',
  ]);

  final String message;

  @override
  String toString() => 'UnauthenticatedCommandException: $message';
}

/// Authorization policy requiring an active authenticated session.
///
/// Designed for future cloud-backed commands; offline gameplay and local undo
/// remain accessible to guest players.
final class AuthenticatedCommandAuthorization<TCommand>
    implements ICommandAuthorization<TCommand> {
  const AuthenticatedCommandAuthorization(this._authRepository);

  final IAuthRepository _authRepository;

  @override
  Future<void> authorize(TCommand command) async {
    final session = await _authRepository.restoreSession();
    if (session == null) {
      throw const UnauthenticatedCommandException();
    }
  }
}
