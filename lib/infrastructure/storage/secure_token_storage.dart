import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../application/ports/i_token_storage.dart';

/// Encrypted [ITokenStorage] implementation backed by [FlutterSecureStorage].
final class SecureTokenStorage implements ITokenStorage {
  const SecureTokenStorage({
    this._storage = const FlutterSecureStorage(),
    this._tokenKey = defaultTokenKey,
  });

  /// Dedicated secure storage key used to persist the active session JWT.
  static const String defaultTokenKey = 'hexablock_jwt_token';

  final FlutterSecureStorage _storage;
  final String _tokenKey;

  @override
  Future<String?> readToken() => _storage.read(key: _tokenKey);

  @override
  Future<void> writeToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  @override
  Future<void> deleteToken() => _storage.delete(key: _tokenKey);
}
