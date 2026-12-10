import 'dart:convert';

import '../../application/dtos/auth_dtos.dart';
import '../../application/ports/i_api_client.dart';

/// Maps backend authentication JSON responses, JWT payloads, and [ApiException]s
/// to application DTOs and typed [AuthFailure]s.
///
/// Aligns with `AuthResponseDto` (`{ "token": string, "user": { "id": string, "username": string } }`).
final class AuthMapper {
  const AuthMapper();

  static const String defaultRole = 'player';
  static const String defaultRestoredUsername = 'player';

  /// Converts a decoded JSON body from `POST /auth/register` or `POST /auth/login`
  /// into an [AuthSessionDto].
  AuthSessionDto fromResponseBody(Object? body) {
    if (body is! Map<String, Object?>) {
      throw const FormatException('Auth response body must be a JSON object.');
    }

    final token = body['token'];
    if (token is! String || token.trim().isEmpty) {
      throw const FormatException('Auth response is missing a valid token.');
    }

    final jwtClaims = tryDecodeJwtPayload(token);
    final userNode = body['user'];
    final userMap = userNode is Map<String, Object?> ? userNode : null;

    final userId =
        _nonEmptyString(userMap?['id']) ??
        _nonEmptyString(body['id']) ??
        _nonEmptyString(jwtClaims?['sub']);

    final username =
        _nonEmptyString(userMap?['username']) ??
        _nonEmptyString(body['username']) ??
        _nonEmptyString(jwtClaims?['username']);

    if (username == null) {
      throw const FormatException('Auth response is missing a valid username.');
    }

    final role =
        _nonEmptyString(userMap?['role']) ??
        _nonEmptyString(body['role']) ??
        _nonEmptyString(jwtClaims?['role']) ??
        defaultRole;

    return AuthSessionDto(
      token: token,
      username: username,
      role: role,
      userId: userId,
    );
  }

  /// Rebuilds an [AuthSessionDto] from a persisted [token] and optional
  /// [persistedUsername] stored alongside the JWT.
  ///
  /// Returns `null` when [token] is a JWT whose `exp` claim is at or before [now].
  /// Returns a clean fallback session when [token] is non-empty but not a decodable JWT.
  AuthSessionDto? sessionFromToken(
    String token, {
    DateTime? now,
    String? persistedUsername,
  }) {
    final trimmed = token.trim();
    if (trimmed.isEmpty) return null;

    final resolvedPersistedUsername = _nonEmptyString(persistedUsername);
    final claims = tryDecodeJwtPayload(trimmed);
    if (claims == null) {
      return AuthSessionDto(
        token: trimmed,
        username: resolvedPersistedUsername ?? defaultRestoredUsername,
        role: defaultRole,
      );
    }

    final exp = claims['exp'];
    if (exp is num) {
      final expiresAt = DateTime.fromMillisecondsSinceEpoch(
        exp.toInt() * 1000,
        isUtc: true,
      );
      final currentUtc = (now ?? DateTime.now()).toUtc();
      if (!expiresAt.isAfter(currentUtc)) {
        return null;
      }
    }

    final userId =
        _nonEmptyString(claims['sub']) ?? _nonEmptyString(claims['userId']);
    final username =
        resolvedPersistedUsername ??
        _nonEmptyString(claims['username']) ??
        _nonEmptyString(claims['preferred_username']) ??
        defaultRestoredUsername;
    final role = _nonEmptyString(claims['role']) ?? defaultRole;

    return AuthSessionDto(
      token: trimmed,
      username: username,
      role: role,
      userId: userId,
    );
  }

  /// Translates a transport or HTTP [ApiException] into a typed [AuthFailure].
  AuthFailure fromApiException(ApiException exception) {
    if (exception.isConnectivityError) {
      return AuthFailure.networkError(exception.message);
    }
    if (exception.statusCode == 401) {
      return AuthFailure.invalidCredentials(exception.message);
    }
    if (exception.statusCode == 409 || exception.code == 'USERNAME_TAKEN') {
      return AuthFailure.usernameTaken(exception.message);
    }
    if (exception.statusCode == 400 || exception.statusCode == 422) {
      return AuthFailure.validationError(_extractValidationMessage(exception));
    }
    return AuthFailure.unexpected(exception.message);
  }

  /// Pure-Dart base64url decoder for the payload segment of a JWT.
  Map<String, Object?>? tryDecodeJwtPayload(String token) {
    final segments = token.split('.');
    if (segments.length != 3) return null;

    try {
      final normalized = base64Url.normalize(segments[1]);
      final decodedBytes = base64Url.decode(normalized);
      final decodedJson = jsonDecode(utf8.decode(decodedBytes));
      if (decodedJson is Map<String, Object?>) {
        return decodedJson;
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  static String _extractValidationMessage(ApiException exception) {
    final details = exception.details;
    if (details is List && details.isNotEmpty) {
      final first = details.first;
      if (first is Map<String, Object?>) {
        final detailMessage = _nonEmptyString(first['message']);
        if (detailMessage != null) {
          return detailMessage;
        }
      }
    }
    return exception.message;
  }

  static String? _nonEmptyString(Object? value) {
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) return trimmed;
    }
    return null;
  }
}
