import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/ports/i_api_client.dart';
import 'package:hexablock_suite/infrastructure/network/api_config.dart';
import 'package:hexablock_suite/infrastructure/network/http_api_client.dart';

import '../fakes/fake_http_client.dart';
import '../fakes/in_memory_token_storage.dart';

/// Testing API driving [HttpApiClient] with in-memory HTTP and token doubles.
final class HttpApiClientTestApi {
  final FakeHttpClient _httpClient = FakeHttpClient();
  final InMemoryTokenStorage _tokenStorage = InMemoryTokenStorage();

  ApiConfig _config = ApiConfig(baseUrl: 'https://api.hexablock.test/');
  late HttpApiClient _sut = _buildClient();

  ApiResponse? _response;
  Object? _capturedError;

  // --- GIVEN ---

  HttpApiClientTestApi givenApiBaseUrl(
    String baseUrl, {
    Duration timeout = const Duration(seconds: 5),
  }) {
    _config = ApiConfig(baseUrl: baseUrl, timeout: timeout);
    _sut = _buildClient();
    return this;
  }

  HttpApiClientTestApi givenStoredAuthToken(String token) {
    _tokenStorage.writeToken(token);
    return this;
  }

  HttpApiClientTestApi givenNoStoredAuthToken() {
    _tokenStorage.deleteToken();
    return this;
  }

  HttpApiClientTestApi givenBackendRespondsJson({
    required int statusCode,
    required Object? payload,
  }) {
    _httpClient.respondWith(
      statusCode: statusCode,
      body: payload == null ? '' : jsonEncode(payload),
    );
    return this;
  }

  HttpApiClientTestApi givenBackendRespondsRaw({
    required int statusCode,
    required String rawBody,
    String contentType = 'text/html; charset=utf-8',
  }) {
    _httpClient.respondWith(
      statusCode: statusCode,
      body: rawBody,
      headers: <String, String>{'content-type': contentType},
    );
    return this;
  }

  HttpApiClientTestApi givenBackendNeverRespondsWithin(Duration timeout) {
    _config = ApiConfig(
      baseUrl: 'https://api.hexablock.test',
      timeout: timeout,
    );
    _sut = _buildClient();
    _httpClient.hangWithoutResponding();
    return this;
  }

  HttpApiClientTestApi givenNetworkSocketFailsWith(String message) {
    _httpClient.failWith(SocketException(message));
    return this;
  }

  // --- WHEN ---

  Future<HttpApiClientTestApi> whenGetIsSent(
    String path, {
    Map<String, String>? queryParameters,
    bool requiresAuth = false,
  }) async {
    await _capture(
      () => _sut.get(
        path,
        queryParameters: queryParameters,
        requiresAuth: requiresAuth,
      ),
    );
    return this;
  }

  Future<HttpApiClientTestApi> whenPostIsSent(
    String path, {
    Map<String, String>? queryParameters,
    Object? body,
    bool requiresAuth = false,
  }) async {
    await _capture(
      () => _sut.post(
        path,
        queryParameters: queryParameters,
        body: body,
        requiresAuth: requiresAuth,
      ),
    );
    return this;
  }

  Future<HttpApiClientTestApi> whenPutIsSent(
    String path, {
    Map<String, String>? queryParameters,
    Object? body,
    bool requiresAuth = false,
  }) async {
    await _capture(
      () => _sut.put(
        path,
        queryParameters: queryParameters,
        body: body,
        requiresAuth: requiresAuth,
      ),
    );
    return this;
  }

  // --- THEN ---

  void thenSucceededWithStatusAndBody(
    int expectedStatus,
    Object? expectedBody,
  ) {
    expect(_capturedError, isNull, reason: 'Unexpected error: $_capturedError');
    expect(_response, isNotNull);
    expect(_response!.statusCode, expectedStatus);
    expect(_response!.body, expectedBody);
  }

  void thenOutboundRequestMatched({
    required String method,
    required String expectedUrl,
    Object? expectedJsonBody,
  }) {
    final request = _httpClient.lastRequest;
    expect(request.method, method);
    expect(request.uri.toString(), expectedUrl);
    expect(_headerValue(request.headers, 'accept'), 'application/json');
    expect(
      _headerValue(request.headers, 'content-type'),
      startsWith('application/json'),
    );
    if (expectedJsonBody != null) {
      expect(jsonDecode(request.body), expectedJsonBody);
    }
  }

  void thenAuthorizationHeaderWasSent(String expectedHeaderValue) {
    final authHeader = _headerValue(
      _httpClient.lastRequest.headers,
      'authorization',
    );
    expect(authHeader, expectedHeaderValue);
  }

  void thenNoAuthorizationHeaderWasSent() {
    final authHeader = _headerValue(
      _httpClient.lastRequest.headers,
      'authorization',
    );
    expect(authHeader, isNull);
  }

  void thenFailedWithHttpApiException({
    required int expectedStatus,
    required String expectedCode,
    required String expectedMessage,
    Object? expectedDetails,
    bool expectUnauthorized = false,
  }) {
    expect(_response, isNull);
    expect(_capturedError, isA<ApiException>());
    final exception = _capturedError! as ApiException;
    expect(exception.statusCode, expectedStatus);
    expect(exception.code, expectedCode);
    expect(exception.message, expectedMessage);
    if (expectedDetails != null) {
      expect(exception.details, expectedDetails);
    }
    expect(exception.isUnauthorized, expectUnauthorized);
    expect(exception.isConnectivityError, isFalse);
  }

  void thenFailedWithTimeoutApiException() {
    expect(_response, isNull);
    expect(_capturedError, isA<ApiException>());
    final exception = _capturedError! as ApiException;
    expect(exception.statusCode, isNull);
    expect(exception.code, ApiException.timeoutErrorCode);
    expect(exception.isTimeout, isTrue);
    expect(exception.isNetworkError, isFalse);
    expect(exception.isConnectivityError, isTrue);
  }

  void thenFailedWithNetworkApiException() {
    expect(_response, isNull);
    expect(_capturedError, isA<ApiException>());
    final exception = _capturedError! as ApiException;
    expect(exception.statusCode, isNull);
    expect(exception.code, ApiException.networkErrorCode);
    expect(exception.isNetworkError, isTrue);
    expect(exception.isTimeout, isFalse);
    expect(exception.isConnectivityError, isTrue);
  }

  // --- Support ---

  HttpApiClient _buildClient() => HttpApiClient(
    config: _config,
    tokenStorage: _tokenStorage,
    httpClient: _httpClient,
  );

  Future<void> _capture(Future<ApiResponse> Function() operation) async {
    _response = null;
    _capturedError = null;
    try {
      _response = await operation();
    } catch (error) {
      _capturedError = error;
    }
  }

  static String? _headerValue(Map<String, String> headers, String lowerKey) {
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == lowerKey) {
        return entry.value;
      }
    }
    return null;
  }
}
