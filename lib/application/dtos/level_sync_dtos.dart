/// Locally cached level definition stored in SQLite `cached_levels`.
final class CachedLevelRecord {
  const CachedLevelRecord({
    required this.gameId,
    required this.levelId,
    required this.order,
    required this.payloadJson,
    required this.updatedAt,
  });

  final String gameId;
  final String levelId;
  final int order;
  final String payloadJson;
  final DateTime updatedAt;
}

/// Summary returned by [SyncLevelsUseCase] after attempting incremental sync.
final class SyncLevelsResultDto {
  const SyncLevelsResultDto({
    required this.gameId,
    this.updatedCount = 0,
    this.skippedBecauseOffline = false,
    this.errorMessage,
  });

  final String gameId;
  final int updatedCount;
  final bool skippedBecauseOffline;
  final String? errorMessage;

  bool get hasError => errorMessage != null;
}
