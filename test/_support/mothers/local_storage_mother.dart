import 'dart:convert';

/// Object Mother providing valid rows for SQLite persistence integration tests.
final class LocalStorageMother {
  const LocalStorageMother._();

  static const String linesGameId = 'hexa_line';
  static const String mergeGameId = 'hexa_merge';
  static const String fitGameId = 'hexa_fit';
  static const String sortGameId = 'hexa_sort';

  /// Hypothetical 5th game identifier used to verify schema Open/Closed compliance.
  static const String hypotheticalFifthGameId = 'hexa_blast';

  static Map<String, Object?> progressRow({
    String gameId = linesGameId,
    String entryKey = 'best_score',
    Map<String, Object?>? payload,
    String updatedAt = '2026-10-23T12:00:00Z',
    String syncStatus = 'pending',
  }) => <String, Object?>{
    'game_id': gameId,
    'entry_key': entryKey,
    'payload_json': jsonEncode(payload ?? <String, Object?>{'bestScore': 1800}),
    'updated_at': updatedAt,
    'sync_status': syncStatus,
  };

  static Map<String, Object?> cachedLevelRow({
    String gameId = fitGameId,
    String levelId = 'fit_01',
    int levelOrder = 1,
    Map<String, Object?>? payload,
    String updatedAt = '2026-10-23T12:00:00Z',
  }) => <String, Object?>{
    'game_id': gameId,
    'level_id': levelId,
    'level_order': levelOrder,
    'payload_json': jsonEncode(
      payload ?? <String, Object?>{'radius': 2, 'pieces': 3},
    ),
    'updated_at': updatedAt,
  };
}
