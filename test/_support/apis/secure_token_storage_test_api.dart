import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/infrastructure/storage/secure_token_storage.dart';

/// Testing API driving [SecureTokenStorage] with mocked secure storage values.
final class SecureTokenStorageTestApi {
  late SecureTokenStorage _sut;
  String? _initialTokenSnapshot;
  String? _readResult;

  // --- GIVEN ---

  SecureTokenStorageTestApi givenEmptySecureStorage() {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    _sut = const SecureTokenStorage();
    return this;
  }

  Future<SecureTokenStorageTestApi> givenSecureStorageWithPersistedToken(
    String token,
  ) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues(<String, String>{
      SecureTokenStorage.defaultTokenKey: token,
    });
    _sut = const SecureTokenStorage();
    _initialTokenSnapshot = await _sut.readToken();
    return this;
  }

  // --- WHEN ---

  Future<SecureTokenStorageTestApi> whenTokenIsRead() async {
    _readResult = await _sut.readToken();
    return this;
  }

  Future<SecureTokenStorageTestApi> whenTokenIsWritten(String token) async {
    await _sut.writeToken(token);
    _readResult = await _sut.readToken();
    return this;
  }

  Future<SecureTokenStorageTestApi> whenTokenIsDeleted() async {
    await _sut.deleteToken();
    _readResult = await _sut.readToken();
    return this;
  }

  Future<SecureTokenStorageTestApi> whenUsernameIsWritten(
    String username,
  ) async {
    await _sut.writeUsername(username);
    _readResult = await _sut.readUsername();
    return this;
  }

  Future<SecureTokenStorageTestApi> whenUsernameIsDeleted() async {
    await _sut.deleteUsername();
    _readResult = await _sut.readUsername();
    return this;
  }

  // --- THEN ---

  void thenReadTokenEquals(String? expectedToken) {
    expect(_readResult, expectedToken);
  }

  void thenPreviouslyStoredTokenWasRemoved(String expectedPreviousToken) {
    expect(_initialTokenSnapshot, expectedPreviousToken);
    expect(_readResult, isNull);
  }
}
