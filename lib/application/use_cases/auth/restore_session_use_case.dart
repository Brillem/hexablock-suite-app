import '../../dtos/auth_dtos.dart';
import '../../ports/i_auth_repository.dart';

/// Restores a previously persisted player session when a valid token exists.
final class RestoreSessionUseCase {
  const RestoreSessionUseCase(this._repository);

  final IAuthRepository _repository;

  Future<AuthSessionDto?> execute() => _repository.restoreSession();
}
