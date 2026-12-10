import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../application/ports/i_api_client.dart';
import '../../application/ports/i_token_storage.dart';
import 'api_config.dart';

/// [IApiClient] implementation backed by an injectable `package:http` [http.Client].
final class HttpApiClient implements IApiClient {
  HttpApiClient({
    required this._config,
    required this._tokenStorage,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  final ApiConfig _config;
  final ITokenStorage _tokenStorage;
  final http.Client _httpClient;

  @override
  Future<ApiResponse> get(
    String path, {
    Map<String, String>? queryParameters,
    bool requiresAuth = false,
  }) => _sendRequest(
    method: 'GET',
    path: path,
    queryParameters: queryParameters,
    requiresAuth: requiresAuth,
  );

  @override
  Future<ApiResponse> post(
    String path, {
    Map<String, String>? queryParameters,
    Object? body,
    bool requiresAuth = false,
  }) => _sendRequest(
    method: 'POST',
    path: path,
    queryParameters: queryParameters,
    body: body,
    requiresAuth: requiresAuth,
  );

  @override
  Future<ApiResponse> put(
    String path, {
    Map<String, String>? queryParameters,
    Object? body,
    bool requiresAuth = false,
  }) => _sendRequest(
    method: 'PUT',
    path: path,
    queryParameters: queryParameters,
    body: body,
    requiresAuth: requiresAuth,
  );

  Future<ApiResponse> _sendRequest({
    required String method,
    required String path,
    Map<String, String>? queryParameters,
    Object? body,
    required bool requiresAuth,
  }) async {
    final uri = _config.resolveUri(path, queryParameters: queryParameters);
    final request = http.Request(method, uri);
    request.headers['Accept'] = 'application/json';
    request.headers['Content-Type'] = 'application/json';

    if (requiresAuth) {
      final token = await _tokenStorage.readToken();
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
    }

    if (body != null) {
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await _executeWithTimeout(request);
    } on TimeoutException catch (error) {
      throw ApiException.timeout(details: error.toString());
    } on SocketException catch (error) {
      throw ApiException.networkError(
        message: error.message.isNotEmpty
            ? error.message
            : 'Network connection failed.',
        details: error.toString(),
      );
    } on http.ClientException catch (error) {
      throw ApiException.networkError(
        message: error.message,
        details: error.toString(),
      );
    }

    if (response.statusCode >= 400) {
      throw _parseErrorResponse(response);
    }

    final rawBody = response.body;
    if (rawBody.trim().isEmpty) {
      return ApiResponse(statusCode: response.statusCode);
    }

    return ApiResponse(
      statusCode: response.statusCode,
      body: jsonDecode(rawBody),
    );
  }

  Future<http.Response> _executeWithTimeout(http.BaseRequest request) async {
    return () async {
      final streamed = await _httpClient.send(request);
      return http.Response.fromStream(streamed);
    }().timeout(_config.timeout);
  }

  ApiException _parseErrorResponse(http.Response response) {
    final statusCode = response.statusCode;
    final defaultCode = statusCode == 401
        ? ApiException.unauthorizedErrorCode
        : ApiException.unknownHttpErrorCode;
    final defaultMessage = 'HTTP request failed with status $statusCode.';
    final rawBody = response.body;

    if (rawBody.trim().isEmpty) {
      return ApiException.http(
        statusCode: statusCode,
        code: defaultCode,
        message: defaultMessage,
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(rawBody);
    } on FormatException {
      return ApiException.http(
        statusCode: statusCode,
        code: defaultCode,
        message: defaultMessage,
        details: rawBody,
      );
    }

    if (decoded is Map<String, Object?>) {
      final errorNode = decoded['error'];
      if (errorNode is Map<String, Object?>) {
        final rawCode = errorNode['code'];
        final rawMessage = errorNode['message'];
        return ApiException.http(
          statusCode: statusCode,
          code: rawCode is String && rawCode.isNotEmpty ? rawCode : defaultCode,
          message: rawMessage is String && rawMessage.isNotEmpty
              ? rawMessage
              : defaultMessage,
          details: errorNode['details'],
        );
      }
    }

    return ApiException.http(
      statusCode: statusCode,
      code: defaultCode,
      message: defaultMessage,
      details: decoded,
    );
  }
}
