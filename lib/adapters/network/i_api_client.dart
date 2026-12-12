import '../../application/ports/remote_gateway_exception.dart';

/// Transport-agnostic HTTP client contract for backend API communication.
abstract interface class IApiClient {
  /// Sends an HTTP GET request to [path].
  Future<ApiResponse> get(
    String path, {
    Map<String, String>? queryParameters,
    bool requiresAuth = false,
  });

  /// Sends an HTTP POST request to [path] with an optional JSON-encodable [body].
  Future<ApiResponse> post(
    String path, {
    Map<String, String>? queryParameters,
    Object? body,
    bool requiresAuth = false,
  });

  /// Sends an HTTP PUT request to [path] with an optional JSON-encodable [body].
  Future<ApiResponse> put(
    String path, {
    Map<String, String>? queryParameters,
    Object? body,
    bool requiresAuth = false,
  });
}

/// Decoded HTTP response returned by [IApiClient].
final class ApiResponse {
  const ApiResponse({required this.statusCode, this.body});

  /// HTTP status code (e.g. `200`, `201`, `204`).
  final int statusCode;

  /// Decoded JSON payload, or `null` when the response body is empty.
  final Object? body;
}

/// Typed failure thrown by [IApiClient] on connectivity or HTTP error responses.
///
/// Aligns with the backend error envelope `{ "error": { "code", "message", "details" } }`.
final class ApiException implements RemoteGatewayException {
  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
    this.details,
    this.isNetworkError = false,
    this.isTimeout = false,
  });

  /// Creates an exception representing an unreachable host or socket failure.
  factory ApiException.networkError({
    String message = 'Network connection failed.',
    Object? details,
  }) => ApiException(
    code: networkErrorCode,
    message: message,
    details: details,
    isNetworkError: true,
  );

  /// Creates an exception representing an expired request timeout.
  factory ApiException.timeout({
    String message = 'Request timed out.',
    Object? details,
  }) => ApiException(
    code: timeoutErrorCode,
    message: message,
    details: details,
    isTimeout: true,
  );

  /// Creates an exception representing a `401 Unauthorized` response.
  factory ApiException.unauthorized({
    String code = unauthorizedErrorCode,
    String message = 'Unauthorized request.',
    Object? details,
  }) => ApiException(
    statusCode: 401,
    code: code,
    message: message,
    details: details,
  );

  /// Creates an exception for an HTTP response with status `>= 400`.
  factory ApiException.http({
    required int statusCode,
    required String code,
    required String message,
    Object? details,
  }) => ApiException(
    statusCode: statusCode,
    code: code,
    message: message,
    details: details,
  );

  static const String networkErrorCode = 'NETWORK_ERROR';
  static const String timeoutErrorCode = 'TIMEOUT';
  static const String unauthorizedErrorCode = 'UNAUTHORIZED';
  static const String unknownHttpErrorCode = 'HTTP_ERROR';

  /// HTTP status code, or `null` when the request failed before receiving a response.
  final int? statusCode;

  /// Machine-readable error code from the backend envelope or local transport classification.
  final String code;

  /// Human-readable error summary.
  @override
  final String message;

  /// Optional structured error details returned by the backend or transport layer.
  final Object? details;

  /// Whether the failure originated from a socket or network connectivity error.
  final bool isNetworkError;

  /// Whether the failure originated from exceeding the configured request timeout.
  final bool isTimeout;

  /// Whether the failure is any connectivity error (network or timeout).
  @override
  bool get isConnectivityError => isNetworkError || isTimeout;

  /// Whether the response indicates missing or invalid authentication (`401`).
  bool get isUnauthorized => statusCode == 401 || code == unauthorizedErrorCode;

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, code: $code, message: $message)';
}
