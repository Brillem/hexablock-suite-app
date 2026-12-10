import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/ports/i_api_client.dart';

import '../../_support/apis/http_api_client_test_api.dart';
import '../../_support/mothers/api_payload_mother.dart';

void main() {
  group('HttpApiClient', () {
    test('should_return_decoded_json_and_encode_query_parameters_when_get_succeeds', () async {
      // Arrange
      final expectedPayload = ApiPayloadMother.leaderboardPayload();
      final api = HttpApiClientTestApi()
          .givenApiBaseUrl('https://api.hexablock.test/')
          .givenBackendRespondsJson(statusCode: 200, payload: expectedPayload);

      // Act
      await api.whenGetIsSent(
        '/api/v1/leaderboard',
        queryParameters: <String, String>{'gameId': 'hexa_line', 'limit': '10'},
      );

      // Assert
      api
        ..thenSucceededWithStatusAndBody(200, expectedPayload)
        ..thenOutboundRequestMatched(
          method: 'GET',
          expectedUrl: 'https://api.hexablock.test/api/v1/leaderboard?gameId=hexa_line&limit=10',
        );
    });

    test(
      'should_send_json_body_and_standard_headers_when_post_succeeds',
      () async {
        // Arrange
        final requestBody = ApiPayloadMother.scoreSubmissionRequest();
        final responseBody = ApiPayloadMother.scoreSubmissionResponse();
        final api = HttpApiClientTestApi()
            .givenApiBaseUrl('https://api.hexablock.test')
            .givenBackendRespondsJson(statusCode: 201, payload: responseBody);

        // Act
        await api.whenPostIsSent('api/v1/scores', body: requestBody);

        // Assert
        api
          ..thenSucceededWithStatusAndBody(201, responseBody)
          ..thenOutboundRequestMatched(
            method: 'POST',
            expectedUrl: 'https://api.hexablock.test/api/v1/scores',
            expectedJsonBody: requestBody,
          );
      },
    );

    test(
      'should_send_json_body_and_return_decoded_payload_when_put_succeeds',
      () async {
        // Arrange
        final requestBody = ApiPayloadMother.progressSyncRequest();
        final responseBody = ApiPayloadMother.progressSyncResponse();
        final api = HttpApiClientTestApi()
            .givenApiBaseUrl('https://api.hexablock.test/')
            .givenBackendRespondsJson(statusCode: 200, payload: responseBody);

        // Act
        await api.whenPutIsSent('/api/v1/progress/hexa_fit', body: requestBody);

        // Assert
        api
          ..thenSucceededWithStatusAndBody(200, responseBody)
          ..thenOutboundRequestMatched(
            method: 'PUT',
            expectedUrl: 'https://api.hexablock.test/api/v1/progress/hexa_fit',
            expectedJsonBody: requestBody,
          );
      },
    );

    test('should_return_null_body_when_response_has_empty_payload', () async {
      // Arrange
      final api = HttpApiClientTestApi()
          .givenApiBaseUrl('https://api.hexablock.test')
          .givenBackendRespondsJson(statusCode: 204, payload: null);

      // Act
      await api.whenPutIsSent('/api/v1/progress/ping');

      // Assert
      api.thenSucceededWithStatusAndBody(204, null);
    });

    test('should_attach_bearer_authorization_header_when_requires_auth_is_true_and_token_exists', () async {
      // Arrange
      final api = HttpApiClientTestApi()
          .givenStoredAuthToken(ApiPayloadMother.sampleJwt)
          .givenBackendRespondsJson(
            statusCode: 200,
            payload: ApiPayloadMother.progressSyncResponse(),
          );

      // Act
      await api.whenGetIsSent('/api/v1/progress', requiresAuth: true);

      // Assert
      api.thenAuthorizationHeaderWasSent(
        'Bearer ${ApiPayloadMother.sampleJwt}',
      );
    });

    test('should_omit_authorization_header_when_requires_auth_is_false_even_if_token_exists', () async {
      // Arrange
      final api = HttpApiClientTestApi()
          .givenStoredAuthToken(ApiPayloadMother.sampleJwt)
          .givenBackendRespondsJson(
            statusCode: 200,
            payload: ApiPayloadMother.leaderboardPayload(),
          );

      // Act
      await api.whenGetIsSent('/api/v1/leaderboard', requiresAuth: false);

      // Assert
      api.thenNoAuthorizationHeaderWasSent();
    });

    test('should_omit_authorization_header_when_requires_auth_is_true_but_no_token_is_stored', () async {
      // Arrange
      final api = HttpApiClientTestApi()
          .givenNoStoredAuthToken()
          .givenBackendRespondsJson(
            statusCode: 200,
            payload: ApiPayloadMother.leaderboardPayload(),
          );

      // Act
      await api.whenGetIsSent('/api/v1/progress', requiresAuth: true);

      // Assert
      api.thenNoAuthorizationHeaderWasSent();
    });

    test('should_throw_typed_api_exception_when_backend_returns_400_error_envelope', () async {
      // Arrange
      final api = HttpApiClientTestApi().givenBackendRespondsRaw(
        statusCode: 400,
        rawBody: ApiPayloadMother.badRequestErrorJson(),
        contentType: 'application/json',
      );

      // Act
      await api.whenGetIsSent('/api/v1/leaderboard');

      // Assert
      api.thenFailedWithHttpApiException(
        expectedStatus: 400,
        expectedCode: 'BAD_REQUEST',
        expectedMessage: 'Query parameter limit must be positive.',
        expectedDetails: <String, Object?>{'parameter': 'limit'},
      );
    });

    test('should_throw_unauthorized_api_exception_when_backend_returns_401_error_envelope', () async {
      // Arrange
      final api = HttpApiClientTestApi().givenBackendRespondsRaw(
        statusCode: 401,
        rawBody: ApiPayloadMother.unauthorizedErrorJson(),
        contentType: 'application/json',
      );

      // Act
      await api.whenGetIsSent('/api/v1/progress', requiresAuth: true);

      // Assert
      api.thenFailedWithHttpApiException(
        expectedStatus: 401,
        expectedCode: 'SESSION_EXPIRED',
        expectedMessage: 'Authentication token is invalid or expired.',
        expectUnauthorized: true,
      );
    });

    test('should_throw_typed_api_exception_when_backend_returns_404_error_envelope', () async {
      // Arrange
      final api = HttpApiClientTestApi().givenBackendRespondsRaw(
        statusCode: 404,
        rawBody: ApiPayloadMother.notFoundErrorJson(),
        contentType: 'application/json',
      );

      // Act
      await api.whenGetIsSent('/api/v1/levels/fit_99');

      // Assert
      api.thenFailedWithHttpApiException(
        expectedStatus: 404,
        expectedCode: 'LEVEL_NOT_FOUND',
        expectedMessage: 'Requested level does not exist.',
        expectedDetails: <String, Object?>{'levelId': 'fit_99'},
      );
    });

    test('should_throw_typed_api_exception_with_details_when_backend_returns_422_error_envelope', () async {
      // Arrange
      final api = HttpApiClientTestApi().givenBackendRespondsRaw(
        statusCode: 422,
        rawBody: ApiPayloadMother.unprocessableEntityErrorJson(),
        contentType: 'application/json',
      );

      // Act
      await api.whenPostIsSent(
        '/api/v1/scores',
        body: <String, Object?>{'score': -10},
      );

      // Assert
      api.thenFailedWithHttpApiException(
        expectedStatus: 422,
        expectedCode: 'VALIDATION_ERROR',
        expectedMessage: 'Submitted score payload is invalid.',
        expectedDetails: <Map<String, Object?>>[
          <String, Object?>{'field': 'score', 'reason': 'must be >= 0'},
        ],
      );
    });

    test('should_throw_typed_api_exception_when_backend_returns_500_error_envelope', () async {
      // Arrange
      final api = HttpApiClientTestApi().givenBackendRespondsRaw(
        statusCode: 500,
        rawBody: ApiPayloadMother.internalServerErrorJson(),
        contentType: 'application/json',
      );

      // Act
      await api.whenPostIsSent(
        '/api/v1/scores',
        body: ApiPayloadMother.scoreSubmissionRequest(),
      );

      // Assert
      api.thenFailedWithHttpApiException(
        expectedStatus: 500,
        expectedCode: 'INTERNAL_SERVER_ERROR',
        expectedMessage: 'Unexpected persistence error on server.',
      );
    });

    test('should_throw_fallback_api_exception_when_error_response_body_is_not_valid_json', () async {
      // Arrange
      final rawHtml = ApiPayloadMother.nonJsonGatewayErrorBody();
      final api = HttpApiClientTestApi().givenBackendRespondsRaw(
        statusCode: 502,
        rawBody: rawHtml,
      );

      // Act
      await api.whenGetIsSent('/api/v1/health');

      // Assert
      api.thenFailedWithHttpApiException(
        expectedStatus: 502,
        expectedCode: ApiException.unknownHttpErrorCode,
        expectedMessage: 'HTTP request failed with status 502.',
        expectedDetails: rawHtml,
      );
    });

    test('should_throw_timeout_api_exception_when_request_exceeds_configured_timeout', () async {
      // Arrange
      final api = HttpApiClientTestApi().givenBackendNeverRespondsWithin(
        const Duration(milliseconds: 25),
      );

      // Act
      await api.whenGetIsSent('/api/v1/leaderboard');

      // Assert
      api.thenFailedWithTimeoutApiException();
    });

    test(
      'should_throw_network_api_exception_when_socket_connection_fails',
      () async {
        // Arrange
        final api = HttpApiClientTestApi().givenNetworkSocketFailsWith(
          'Connection refused',
        );

        // Act
        await api.whenGetIsSent('/api/v1/leaderboard');

        // Assert
        api.thenFailedWithNetworkApiException();
      },
    );
  });
}
