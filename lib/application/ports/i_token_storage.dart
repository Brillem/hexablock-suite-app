/// Stores, reads, and clears the active session authentication token.
abstract interface class ITokenStorage {
  /// Returns the persisted token, or `null` when no session token exists.
  Future<String?> readToken();

  /// Persists [token] securely, replacing any previously stored value.
  Future<void> writeToken(String token);

  /// Removes the persisted session token, if any.
  Future<void> deleteToken();
}
