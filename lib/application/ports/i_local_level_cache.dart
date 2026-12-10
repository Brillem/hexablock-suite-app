import '../dtos/level_sync_dtos.dart';

/// Local persistent cache port for downloaded level definitions, keyed by open [gameId].
abstract interface class ILocalLevelCache {
  /// Returns cached levels for [gameId] ordered by `level_order ASC`.
  Future<List<CachedLevelRecord>> readLevels(String gameId);

  /// Returns a single cached level by [gameId] and [levelId], or `null` if absent.
  Future<CachedLevelRecord?> readLevel(String gameId, String levelId);

  /// Returns the latest `updatedAt` timestamp cached for [gameId], or `null` if empty.
  Future<DateTime?> getLatestUpdatedAt(String gameId);

  /// Inserts or replaces [levels] transactionally by `(gameId, levelId)`.
  Future<void> upsertLevels(List<CachedLevelRecord> levels);
}
