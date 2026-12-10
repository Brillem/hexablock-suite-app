/// Configuration for backend HTTP communication.
///
/// Reads `API_BASE_URL` from compile-time `--dart-define` values when no
/// explicit [baseUrl] override is supplied, falling back to
/// [defaultBaseUrl] for local development.
final class ApiConfig {
  ApiConfig({String? baseUrl, this.timeout = defaultTimeout})
    : baseUrl = _normalizeBaseUrl(baseUrl ?? _environmentBaseUrl);

  static const String defaultBaseUrl = 'http://localhost:3000';
  static const Duration defaultTimeout = Duration(seconds: 15);

  static const String _environmentBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: defaultBaseUrl,
  );

  /// Normalized base URL without trailing slashes.
  final String baseUrl;

  /// Maximum duration allowed for an HTTP request before failing with timeout.
  final Duration timeout;

  /// Resolves [path] and optional [queryParameters] against [baseUrl].
  Uri resolveUri(String path, {Map<String, String>? queryParameters}) {
    final trimmedPath = path.trim();
    final normalizedPath = trimmedPath.isEmpty
        ? ''
        : (trimmedPath.startsWith('/') ? trimmedPath : '/$trimmedPath');
    final uri = Uri.parse('$baseUrl$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: queryParameters);
  }

  static String _normalizeBaseUrl(String rawUrl) {
    var candidate = rawUrl.trim();
    if (candidate.isEmpty) {
      candidate = defaultBaseUrl;
    }
    while (candidate.endsWith('/')) {
      candidate = candidate.substring(0, candidate.length - 1);
    }
    return candidate;
  }
}
