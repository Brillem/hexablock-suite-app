import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/infrastructure/network/api_config.dart';

/// Testing API encapsulating [ApiConfig] construction and assertions.
final class ApiConfigTestApi {
  String? _configuredBaseUrl;
  Duration? _configuredTimeout;
  late ApiConfig _config;

  // --- GIVEN ---

  ApiConfigTestApi givenDefaultEnvironmentParameters() {
    _configuredBaseUrl = null;
    _configuredTimeout = null;
    return this;
  }

  ApiConfigTestApi givenRawBaseUrl(String rawUrl) {
    _configuredBaseUrl = rawUrl;
    return this;
  }

  ApiConfigTestApi givenCustomTimeout(Duration timeout) {
    _configuredTimeout = timeout;
    return this;
  }

  // --- WHEN ---

  ApiConfigTestApi whenApiConfigIsCreated() {
    _config = _configuredTimeout == null
        ? ApiConfig(baseUrl: _configuredBaseUrl)
        : ApiConfig(baseUrl: _configuredBaseUrl, timeout: _configuredTimeout!);
    return this;
  }

  // --- THEN ---

  void thenBaseUrlEquals(String expectedBaseUrl) {
    expect(_config.baseUrl, expectedBaseUrl);
  }

  void thenTimeoutEquals(Duration expectedTimeout) {
    expect(_config.timeout, expectedTimeout);
  }
}
