import 'package:flutter_test/flutter_test.dart';

import '../_support/apis/dependency_rule_test_api.dart';

void main() {
  group('Dependency rule', () {
    late DependencyRuleTestApi api;

    setUp(() {
      api = DependencyRuleTestApi();
    });

    test('should_keep_the_domain_free_of_outer_layers', () {
      // Arrange
      api.givenTheLayer('domain');

      // Act
      api.whenItsImportsAreRead(
        forbiddenLayers: ['application', 'adapters', 'infrastructure', 'ui'],
      );

      // Assert
      api.thenNoImportPointsOutward();
    });

    test('should_keep_the_application_free_of_outer_layers', () {
      // Arrange
      api.givenTheLayer('application');

      // Act
      api.whenItsImportsAreRead(
        forbiddenLayers: ['adapters', 'infrastructure', 'ui'],
      );

      // Assert
      api.thenNoImportPointsOutward();
    });

    test('should_keep_the_adapters_free_of_infrastructure_and_ui', () {
      // Arrange
      api.givenTheLayer('adapters');

      // Act
      api.whenItsImportsAreRead(forbiddenLayers: ['infrastructure', 'ui']);

      // Assert
      api.thenNoImportPointsOutward();
    });
  });
}
