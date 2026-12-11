import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/auth/http_auth_repository.dart';
import 'package:hexablock_suite/application/dtos/auth_dtos.dart';
import 'package:hexablock_suite/domain/core/either.dart';
import 'package:hexablock_suite/infrastructure/network/api_config.dart';
import 'package:hexablock_suite/infrastructure/network/http_api_client.dart';

import '../fakes/fake_http_client.dart';
import '../fakes/in_memory_token_storage.dart';

/// Testing API driving [HttpAuthRepository] with [FakeHttpClient] and [InMemoryTokenStorage].
final class HttpAuthRepositoryTestApi {
  final FakeHttpClient _httpClient = FakeHttpClient();
  final InMemoryTokenStorage _tokenStorage = InMemoryTokenStorage();
  late final HttpApiClient _apiClient = HttpApiClient(
    config: ApiConfig(baseUrl: 'https://api.hexablock.test'),
    tokenStorage: _tokenStorage,
    httpClient: _httpClient,
  );
  late final HttpAuthRepository _sut = HttpAuthRepository(
    apiClient: _apiClient,
    tokenStorage: _tokenStorage,
  );

  Either<AuthFailure, AuthSessionDto>? _authResult;
  AuthSessionDto? _restoredSession;

  // --- GIVEN ---

  HttpAuthRepositoryTestApi givenBackendRespondsJson({
    required int statusCode,
    required Object? payload,
  }) {
    _httpClient.respondWith(
      statusCode: statusCode,
      body: payload == null ? '' : jsonEncode(payload),
    );
    return this;
  }

  HttpAuthRepositoryTestApi givenBackendRespondsError({
    required int statusCode,
    required String rawJson,
  }) {
    _httpClient.respondWith(statusCode: statusCode, body: rawJson);
    return this;
  }

  HttpAuthRepositoryTestApi givenNetworkIsUnreachable() {
    _httpClient.failWith(const SocketException('Failed host lookup'));
    return this;
  }

  Future<HttpAuthRepositoryTestApi> givenPersistedToken(
    String token, {
    String? persistedUsername,
  }) async {
    await _tokenStorage.writeToken(token);
    if (persistedUsername != null) {
      await _tokenStorage.writeUsername(persistedUsername);
    }
    return this;
  }

  HttpAuthRepositoryTestApi givenNoPersistedToken() {
    _tokenStorage.deleteToken();
    return this;
  }

  // --- WHEN ---

  Future<HttpAuthRepositoryTestApi> whenRegisterIsCalled(
    AuthCredentialsDto credentials,
  ) async {
    _authResult = await _sut.register(credentials);
    return this;
  }

  Future<HttpAuthRepositoryTestApi> whenLoginIsCalled(
    AuthCredentialsDto credentials,
  ) async {
    _authResult = await _sut.login(credentials);
    return this;
  }

  Future<HttpAuthRepositoryTestApi> whenLogoutIsCalled() async {
    await _sut.logout();
    return this;
  }

  Future<HttpAuthRepositoryTestApi> whenSessionIsRestored() async {
    _restoredSession = await _sut.restoreSession();
    return this;
  }

  /// Simulates a cold app restart by creating a brand-new [HttpAuthRepository]
  /// over the same persisted [InMemoryTokenStorage] without any in-memory cache.
  Future<HttpAuthRepositoryTestApi> whenAppRestartsAndRestoresSession() async {
    final restartedRepo = HttpAuthRepository(
      apiClient: _apiClient,
      tokenStorage: _tokenStorage,
    );
    _restoredSession = await restartedRepo.restoreSession();
    return this;
  }

  // --- THEN ---

  void thenSucceededWithSessionAndPersistedToken({
    required String expectedToken,
    required String expectedUsername,
    required String expectedRole,
    String? expectedUserId,
  }) {
    final session = _authResult!.fold(
      (failure) => fail('Expected auth success, got $failure'),
      (session) => session,
    );
    expect(session.token, expectedToken);
    expect(session.username, expectedUsername);
    expect(session.role, expectedRole);
    expect(session.userId, expectedUserId);
    expect(_tokenStorage.currentToken, expectedToken);
  }

  void thenOutboundPostMatched({
    required String expectedPath,
    required AuthCredentialsDto expectedCredentials,
  }) {
    final request = _httpClient.lastRequest;
    expect(request.method, 'POST');
    expect(request.uri.path, expectedPath);
    expect(request.headers['Authorization'], isNull);
    expect(jsonDecode(request.body), <String, Object?>{
      'username': expectedCredentials.username,
      'password': expectedCredentials.password,
    });
  }

  void thenFailedWith({
    required AuthFailureCode expectedCode,
    String? expectedMessageContains,
  }) {
    final failure = _authResult!.fold(
      (failure) => failure,
      (session) => fail('Expected $expectedCode, got $session'),
    );
    expect(failure.code, expectedCode);
    if (expectedMessageContains != null) {
      expect(failure.message, contains(expectedMessageContains));
    }
    expect(_tokenStorage.currentToken, isNull);
  }

  void thenTokenWasClearedFromStorage() {
    expect(_tokenStorage.currentToken, isNull);
    expect(_tokenStorage.currentUsername, isNull);
  }

  void thenRestoredSessionMatched({
    required String expectedToken,
    required String expectedUsername,
    required String expectedRole,
    String? expectedUserId,
  }) {
    expect(_restoredSession, isNotNull);
    expect(_restoredSession!.token, expectedToken);
    expect(_restoredSession!.username, expectedUsername);
    expect(_restoredSession!.role, expectedRole);
    expect(_restoredSession!.userId, expectedUserId);
  }

  void thenNoSessionWasRestoredAndTokenWasCleared() {
    expect(_restoredSession, isNull);
    expect(_tokenStorage.currentToken, isNull);
    expect(_tokenStorage.currentUsername, isNull);
  }
}
