import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/infrastructure/network/api_config.dart';

import '../../_support/apis/api_config_test_api.dart';

void main() {
  group('ApiConfig', () {
    test('should_use_default_localhost_url_and_15_second_timeout_when_created_with_defaults', () {
      // Arrange
      final api = ApiConfigTestApi().givenDefaultEnvironmentParameters();

      // Act
      api.whenApiConfigIsCreated();

      // Assert
      api
        ..thenBaseUrlEquals('http://localhost:3000')
        ..thenTimeoutEquals(const Duration(seconds: 15));
    });

    test(
      'should_remove_single_trailing_slash_when_base_url_ends_with_slash',
      () {
        // Arrange
        final api = ApiConfigTestApi().givenRawBaseUrl(
          'https://api.hexablock.example.com/',
        );

        // Act
        api.whenApiConfigIsCreated();

        // Assert
        api.thenBaseUrlEquals('https://api.hexablock.example.com');
      },
    );

    test('should_remove_multiple_trailing_slashes_when_base_url_ends_with_repeated_slashes', () {
      // Arrange
      final api = ApiConfigTestApi().givenRawBaseUrl(
        'https://api.hexablock.example.com/v1///',
      );

      // Act
      api.whenApiConfigIsCreated();

      // Assert
      api.thenBaseUrlEquals('https://api.hexablock.example.com/v1');
    });

    test('should_preserve_normalized_url_and_custom_timeout_when_explicit_values_are_provided', () {
      // Arrange
      final api = ApiConfigTestApi()
          .givenRawBaseUrl('https://staging.hexablock.example.com')
          .givenCustomTimeout(const Duration(seconds: 30));

      // Act
      api.whenApiConfigIsCreated();

      // Assert
      api
        ..thenBaseUrlEquals('https://staging.hexablock.example.com')
        ..thenTimeoutEquals(const Duration(seconds: 30));
      expect(ApiConfig.defaultTimeout, const Duration(seconds: 15));
    });
  });
}
