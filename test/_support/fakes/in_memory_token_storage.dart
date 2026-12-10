import 'package:hexablock_suite/application/ports/i_token_storage.dart';

/// In-memory fake implementation of [ITokenStorage] for deterministic tests.
final class InMemoryTokenStorage implements ITokenStorage {
  InMemoryTokenStorage({String? initialToken}) : _token = initialToken;

  String? _token;

  /// Current stored token snapshot without asynchronous ceremony.
  String? get currentToken => _token;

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
}
