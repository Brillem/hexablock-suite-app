import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../application/ports/i_token_storage.dart';

/// Encrypted [ITokenStorage] and [ISessionMetadataStorage] implementation
/// backed by [FlutterSecureStorage].
final class SecureTokenStorage
    implements ITokenStorage, ISessionMetadataStorage {
  const SecureTokenStorage({
    this._storage = const FlutterSecureStorage(),
    this._tokenKey = defaultTokenKey,
    this._usernameKey = defaultUsernameKey,
  });

  /// Dedicated secure storage key used to persist the active session JWT.
  static const String defaultTokenKey = 'hexablock_jwt_token';

  /// Dedicated secure storage key used to persist the signed-in username.
  static const String defaultUsernameKey = 'hexablock_session_username';

  final FlutterSecureStorage _storage;
  final String _tokenKey;
  final String _usernameKey;

  @override
  Future<String?> readToken() => _storage.read(key: _tokenKey);

  @override
  Future<void> writeToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  @override
  Future<void> deleteToken() => _storage.delete(key: _tokenKey);

  @override
  Future<String?> readUsername() => _storage.read(key: _usernameKey);

  @override
  Future<void> writeUsername(String username) =>
      _storage.write(key: _usernameKey, value: username);

  @override
  Future<void> deleteUsername() => _storage.delete(key: _usernameKey);
}
