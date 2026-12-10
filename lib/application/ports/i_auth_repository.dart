import '../../domain/core/either.dart';
import '../dtos/auth_dtos.dart';

/// Port abstracting remote authentication and local session persistence.
abstract interface class IAuthRepository {
  /// Registers a new player account and persists the resulting session token.
  Future<Either<AuthFailure, AuthSessionDto>> register(
    AuthCredentialsDto credentials,
  );

  /// Authenticates an existing player and persists the resulting session token.
  Future<Either<AuthFailure, AuthSessionDto>> login(
    AuthCredentialsDto credentials,
  );

  /// Clears the persisted session token and in-memory session state.
  Future<void> logout();

  /// Restores a previously persisted session if a valid, non-expired token exists.
  Future<AuthSessionDto?> restoreSession();
}
