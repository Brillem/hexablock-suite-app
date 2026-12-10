/// Stores, reads, and clears the active session authentication token.
abstract interface class ITokenStorage {
  /// Returns the persisted token, or `null` when no session token exists.
  Future<String?> readToken();

  /// Persists [token] securely, replacing any previously stored value.
  Future<void> writeToken(String token);

  /// Removes the persisted session token, if any.
  Future<void> deleteToken();
}

/// Persists non-secret session display metadata (such as username) alongside the JWT.
abstract interface class ISessionMetadataStorage {
  /// Returns the persisted username, or `null` when none is stored.
  Future<String?> readUsername();

  /// Persists [username], replacing any previously stored value.
  Future<void> writeUsername(String username);

  /// Removes the persisted username, if any.
  Future<void> deleteUsername();
}
