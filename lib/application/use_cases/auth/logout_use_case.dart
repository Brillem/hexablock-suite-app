import '../../ports/i_auth_repository.dart';

/// Signs out the active player and clears persisted credentials.
final class LogoutUseCase {
  const LogoutUseCase(this._repository);

  final IAuthRepository _repository;

  Future<void> execute() => _repository.logout();
}
