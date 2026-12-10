import 'package:hexablock_suite/application/dtos/level_sync_dtos.dart';
import 'package:hexablock_suite/application/ports/i_local_level_cache.dart';

/// Deterministic in-memory [ILocalLevelCache] fake for use-case and repository tests.
final class InMemoryLocalLevelCache implements ILocalLevelCache {
  final Map<String, Map<String, CachedLevelRecord>> _recordsByGame =
      <String, Map<String, CachedLevelRecord>>{};

  @override
  Future<List<CachedLevelRecord>> readLevels(String gameId) async {
    final gameMap = _recordsByGame[gameId];
    if (gameMap == null) return const <CachedLevelRecord>[];
    final records = gameMap.values.toList()
      ..sort((a, b) {
        final orderComparison = a.order.compareTo(b.order);
        return orderComparison != 0
            ? orderComparison
            : a.levelId.compareTo(b.levelId);
      });
    return records;
  }

  @override
  Future<CachedLevelRecord?> readLevel(String gameId, String levelId) async =>
      _recordsByGame[gameId]?[levelId];

  @override
  Future<DateTime?> getLatestUpdatedAt(String gameId) async {
    final gameMap = _recordsByGame[gameId];
    if (gameMap == null || gameMap.isEmpty) return null;
    DateTime? latest;
    for (final record in gameMap.values) {
      if (latest == null || record.updatedAt.isAfter(latest)) {
        latest = record.updatedAt;
      }
    }
    return latest;
  }

  @override
  Future<void> upsertLevels(List<CachedLevelRecord> levels) async {
    for (final record in levels) {
      _recordsByGame.putIfAbsent(
        record.gameId,
        () => <String, CachedLevelRecord>{},
      )[record.levelId] = record;
    }
  }
}
