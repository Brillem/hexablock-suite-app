import '../dtos/level_sync_dtos.dart';

/// Remote API gateway for downloading public level definitions.
abstract interface class ILevelRemoteGateway {
  /// Fetches level definitions for [gameId], optionally filtered by [updatedSince]
  /// (`GET /levels/{gameId}?updatedSince=...`).
  Future<List<CachedLevelRecord>> fetchLevels(
    String gameId, {
    DateTime? updatedSince,
  });

  /// Fetches a single level definition (`GET /levels/{gameId}/{levelId}`).
  Future<CachedLevelRecord> fetchLevel(String gameId, String levelId);
}
