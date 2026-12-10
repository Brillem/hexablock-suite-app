import 'package:flutter_test/flutter_test.dart';

import '../../_support/apis/secure_token_storage_test_api.dart';
import '../../_support/mothers/api_payload_mother.dart';

void main() {
  group('SecureTokenStorage', () {
    test('should_return_null_when_no_token_has_been_stored', () async {
      // Arrange
      final api = SecureTokenStorageTestApi().givenEmptySecureStorage();

      // Act
      await api.whenTokenIsRead();

      // Assert
      api.thenReadTokenEquals(null);
    });

    test('should_persist_and_return_token_when_token_is_written', () async {
      // Arrange
      final api = SecureTokenStorageTestApi().givenEmptySecureStorage();

      // Act
      await api.whenTokenIsWritten(ApiPayloadMother.sampleJwt);

      // Assert
      api.thenReadTokenEquals(ApiPayloadMother.sampleJwt);
    });

    test('should_remove_stored_token_when_token_is_deleted', () async {
      // Arrange
      final api = await SecureTokenStorageTestApi()
          .givenSecureStorageWithPersistedToken(ApiPayloadMother.sampleJwt);

      // Act
      await api.whenTokenIsDeleted();

      // Assert
      api.thenPreviouslyStoredTokenWasRemoved(ApiPayloadMother.sampleJwt);
    });
  });
}
