import '../../../domain/core/either.dart';
import '../../dtos/auth_dtos.dart';
import '../../ports/i_auth_repository.dart';
import '../../ports/i_command_handler.dart';

/// Registers a new player after verifying non-empty credentials.
final class RegisterUseCase
    implements
        ICommandHandler<
          AuthCredentialsDto,
          Either<AuthFailure, AuthSessionDto>
        > {
  const RegisterUseCase(this._repository);

  final IAuthRepository _repository;

  @override
  Future<Either<AuthFailure, AuthSessionDto>> execute(
    AuthCredentialsDto credentials,
  ) async {
    final trimmedUsername = credentials.username.trim();
    if (trimmedUsername.isEmpty || credentials.password.isEmpty) {
      return Left(AuthFailure.validationError());
    }
    return _repository.register(
      AuthCredentialsDto(
        username: trimmedUsername,
        password: credentials.password,
      ),
    );
  }
}
