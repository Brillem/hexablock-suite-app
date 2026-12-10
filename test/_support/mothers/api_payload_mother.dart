import 'dart:convert';

/// Object Mother providing fresh JSON payloads and backend error envelopes.
final class ApiPayloadMother {
  const ApiPayloadMother._();

  static const String sampleJwt = 'sample-jwt-session-token';

  static Map<String, Object?> leaderboardPayload() => <String, Object?>{
    'gameId': 'hexa_line',
    'entries': <Map<String, Object?>>[
      <String, Object?>{'rank': 1, 'alias': 'ARCADE_ACE', 'score': 4200},
    ],
  };

  static Map<String, Object?> scoreSubmissionRequest() => <String, Object?>{
    'gameId': 'hexa_line',
    'score': 4200,
  };

  static Map<String, Object?> scoreSubmissionResponse() => <String, Object?>{
    'accepted': true,
    'bestScore': 4200,
  };

  static Map<String, Object?> progressSyncRequest() => <String, Object?>{
    'entryKey': 'level_1',
    'stars': 3,
  };

  static Map<String, Object?> progressSyncResponse() => <String, Object?>{
    'synced': true,
    'updatedAt': '2026-10-23T15:30:00Z',
  };

  static String jsonOf(Object? payload) => jsonEncode(payload);

  static String backendErrorEnvelope({
    required String code,
    required String message,
    Object? details,
  }) => jsonEncode(<String, Object?>{
    'error': <String, Object?>{
      'code': code,
      'message': message,
      'details': ?details,
    },
  });

  static String badRequestErrorJson() => backendErrorEnvelope(
    code: 'BAD_REQUEST',
    message: 'Query parameter limit must be positive.',
    details: <String, Object?>{'parameter': 'limit'},
  );

  static String unauthorizedErrorJson() => backendErrorEnvelope(
    code: 'SESSION_EXPIRED',
    message: 'Authentication token is invalid or expired.',
  );

  static String notFoundErrorJson() => backendErrorEnvelope(
    code: 'LEVEL_NOT_FOUND',
    message: 'Requested level does not exist.',
    details: <String, Object?>{'levelId': 'fit_99'},
  );

  static String unprocessableEntityErrorJson() => backendErrorEnvelope(
    code: 'VALIDATION_ERROR',
    message: 'Submitted score payload is invalid.',
    details: <Map<String, Object?>>[
      <String, Object?>{'field': 'score', 'reason': 'must be >= 0'},
    ],
  );

  static String internalServerErrorJson() => backendErrorEnvelope(
    code: 'INTERNAL_SERVER_ERROR',
    message: 'Unexpected persistence error on server.',
  );

  static String nonJsonGatewayErrorBody() =>
      '<html><body>502 Bad Gateway</body></html>';
}
