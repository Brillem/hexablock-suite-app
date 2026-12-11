import 'package:hexablock_suite/application/ports/i_token_storage.dart';

/// In-memory fake implementation of [ITokenStorage] and [ISessionMetadataStorage]
/// for deterministic tests.
final class InMemoryTokenStorage
    implements ITokenStorage, ISessionMetadataStorage {
  InMemoryTokenStorage({String? initialToken, String? initialUsername})
    : _token = initialToken,
      _username = initialUsername;

  String? _token;
  String? _username;

  /// Current stored token snapshot without asynchronous ceremony.
  String? get currentToken => _token;

  /// Current stored username snapshot without asynchronous ceremony.
  String? get currentUsername => _username;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> writeToken(String token) async {
    _token = token;
  }

  @override
  Future<void> deleteToken() async {
    _token = null;
  }

  @override
  Future<String?> readUsername() async => _username;

  @override
  Future<void> writeUsername(String username) async {
    _username = username;
  }

  @override
  Future<void> deleteUsername() async {
    _username = null;
  }
}
