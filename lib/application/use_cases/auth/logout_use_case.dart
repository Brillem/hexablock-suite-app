import '../../dtos/command_dtos.dart';
import '../../ports/i_auth_repository.dart';
import '../../ports/i_command_handler.dart';

/// Signs out the active player and clears persisted credentials.
final class LogoutUseCase implements ICommandHandler<EmptyCommand, void> {
  const LogoutUseCase(this._repository);

  final IAuthRepository _repository;

  @override
  Future<void> execute([EmptyCommand command = const EmptyCommand()]) =>
      _repository.logout();
}
