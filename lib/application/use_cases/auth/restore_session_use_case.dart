import '../../dtos/auth_dtos.dart';
import '../../dtos/command_dtos.dart';
import '../../ports/i_auth_repository.dart';
import '../../ports/i_command_handler.dart';

/// Restores a previously persisted player session when a valid token exists.
final class RestoreSessionUseCase
    implements ICommandHandler<EmptyCommand, AuthSessionDto?> {
  const RestoreSessionUseCase(this._repository);

  final IAuthRepository _repository;

  @override
  Future<AuthSessionDto?> execute([
    EmptyCommand command = const EmptyCommand(),
  ]) => _repository.restoreSession();
}
