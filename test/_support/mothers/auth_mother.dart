import 'dart:convert';

import 'package:hexablock_suite/application/dtos/auth_dtos.dart';

/// Object Mother producing valid/invalid auth credentials, JWTs, and backend JSON payloads.
final class AuthMother {
  const AuthMother._();

  static const String sampleUserId = 'usr_01JHEXABLOCK';
  static const String sampleUsername = 'retro_player';
  static const String samplePassword = 'safe-test-password-123';
  static const String sampleRole = 'player';

  static AuthCredentialsDto validCredentials({
    String username = sampleUsername,
    String password = samplePassword,
  }) => AuthCredentialsDto(username: username, password: password);

  static AuthCredentialsDto blankUsernameCredentials() =>
      const AuthCredentialsDto(username: '   ', password: samplePassword);

  static AuthCredentialsDto blankPasswordCredentials() =>
      const AuthCredentialsDto(username: sampleUsername, password: '');

  /// Builds a structurally valid unsigned JWT with a base64url-encoded payload.
  static String buildJwt({
    String sub = sampleUserId,
    String? username = sampleUsername,
    String? role = sampleRole,
    int? expEpochSeconds,
  }) {
    final header = _base64UrlJson(<String, Object?>{
      'alg': 'HS256',
      'typ': 'JWT',
    });
    final payload = _base64UrlJson(<String, Object?>{
      'sub': sub,
      'username': ?username,
      'role': ?role,
      'exp': ?expEpochSeconds,
    });
    return '$header.$payload.test-signature';
  }

  static String validJwt({
    String sub = sampleUserId,
    String username = sampleUsername,
    String role = sampleRole,
  }) {
    final futureExp =
        DateTime.now()
            .toUtc()
            .add(const Duration(hours: 2))
            .millisecondsSinceEpoch ~/
        1000;
    return buildJwt(
      sub: sub,
      username: username,
      role: role,
      expEpochSeconds: futureExp,
    );
  }

  /// Matches the real backend JWT signed by `JwtTokenService.ts` (`sub`, `role`, `exp`, NO `username`).
  static String backendJwtWithoutUsername({
    String sub = sampleUserId,
    String role = sampleRole,
  }) {
    final futureExp =
        DateTime.now()
            .toUtc()
            .add(const Duration(hours: 2))
            .millisecondsSinceEpoch ~/
        1000;
    return buildJwt(
      sub: sub,
      username: null,
      role: role,
      expEpochSeconds: futureExp,
    );
  }

  static String expiredJwt({
    String sub = sampleUserId,
    String username = sampleUsername,
    String role = sampleRole,
  }) {
    final pastExp =
        DateTime.now()
            .toUtc()
            .subtract(const Duration(hours: 1))
            .millisecondsSinceEpoch ~/
        1000;
    return buildJwt(
      sub: sub,
      username: username,
      role: role,
      expEpochSeconds: pastExp,
    );
  }

  static AuthSessionDto activeSession({
    String? token,
    String username = sampleUsername,
    String role = sampleRole,
    String? userId = sampleUserId,
  }) => AuthSessionDto(
    token: token ?? validJwt(username: username, role: role),
    username: username,
    role: role,
    userId: userId,
  );

  /// Matches `AuthResponseDto` in `hexablock-suite-backend/src/adapters/dtos/AuthResponseDto.ts`.
  static Map<String, Object?> backendAuthResponse({
    String? token,
    String userId = sampleUserId,
    String username = sampleUsername,
    String? role,
  }) => <String, Object?>{
    'token': token ?? validJwt(sub: userId, username: username),
    'user': <String, Object?>{
      'id': userId,
      'username': username,
      'role': ?role,
    },
  };

  static String invalidCredentialsErrorJson() => jsonEncode(<String, Object?>{
    'error': <String, Object?>{
      'code': 'INVALID_CREDENTIALS',
      'message': 'Wrong username or password.',
    },
  });

  static String usernameTakenErrorJson() => jsonEncode(<String, Object?>{
    'error': <String, Object?>{
      'code': 'USERNAME_TAKEN',
      'message': 'The username is already taken.',
    },
  });

  static String validationErrorJson() => jsonEncode(<String, Object?>{
    'error': <String, Object?>{
      'code': 'VALIDATION_ERROR',
      'message': 'The request is not valid.',
      'details': <Map<String, Object?>>[
        <String, Object?>{
          'field': 'password',
          'message': 'Must be at least 8 characters.',
        },
      ],
    },
  });

  static String _base64UrlJson(Map<String, Object?> data) =>
      base64Url.encode(utf8.encode(jsonEncode(data))).replaceAll('=', '');
}
