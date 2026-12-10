/// Credentials submitted by a player for registration or sign-in.
final class AuthCredentialsDto {
  const AuthCredentialsDto({required this.username, required this.password});

  final String username;
  final String password;

  @override
  bool operator ==(Object other) =>
      other is AuthCredentialsDto &&
      other.username == username &&
      other.password == password;

  @override
  int get hashCode => Object.hash(username, password);
}

/// Active authenticated session returned by auth use cases.
final class AuthSessionDto {
  const AuthSessionDto({
    required this.token,
    required this.username,
    required this.role,
    this.userId,
  });

  final String token;
  final String username;
  final String role;
  final String? userId;

  @override
  bool operator ==(Object other) =>
      other is AuthSessionDto &&
      other.token == token &&
      other.username == username &&
      other.role == role &&
      other.userId == userId;

  @override
  int get hashCode => Object.hash(token, username, role, userId);
}

/// Typed classification for authentication failures across application and UI layers.
enum AuthFailureCode {
  invalidCredentials,
  usernameTaken,
  validationError,
  networkError,
  unauthorized,
  unexpected,
}

/// Value object describing why an authentication operation failed.
final class AuthFailure {
  const AuthFailure({required this.code, required this.message});

  factory AuthFailure.invalidCredentials([
    String message = 'Invalid username or password.',
  ]) => AuthFailure(code: AuthFailureCode.invalidCredentials, message: message);

  factory AuthFailure.usernameTaken([
    String message = 'Username is already taken.',
  ]) => AuthFailure(code: AuthFailureCode.usernameTaken, message: message);

  factory AuthFailure.validationError([
    String message = 'Username and password are required.',
  ]) => AuthFailure(code: AuthFailureCode.validationError, message: message);

  factory AuthFailure.networkError([
    String message = 'Could not reach the server. Check your connection.',
  ]) => AuthFailure(code: AuthFailureCode.networkError, message: message);

  factory AuthFailure.unauthorized([
    String message = 'Authentication is required.',
  ]) => AuthFailure(code: AuthFailureCode.unauthorized, message: message);

  factory AuthFailure.unexpected([
    String message = 'An unexpected authentication error occurred.',
  ]) => AuthFailure(code: AuthFailureCode.unexpected, message: message);

  final AuthFailureCode code;
  final String message;

  @override
  bool operator ==(Object other) =>
      other is AuthFailure && other.code == code && other.message == message;

  @override
  int get hashCode => Object.hash(code, message);

  @override
  String toString() => 'AuthFailure(code: $code, message: $message)';
}
