import 'dart:convert';

import 'package:hexablock_suite/application/dtos/level_sync_dtos.dart';

/// Object Mother producing `StoredLevelResponseDto`-compatible Fit and Sort
/// level JSON payloads and [CachedLevelRecord] instances.
final class LevelSyncMother {
  const LevelSyncMother._();

  static const String hypotheticalFifthGameId = 'blast';

  static final DateTime t1 = DateTime.utc(2026, 10, 20, 10, 0);
  static final DateTime t2 = DateTime.utc(2026, 10, 23, 16, 30);
  static final DateTime t3 = DateTime.utc(2026, 10, 25, 18, 0);

  /// Matches `FitStoredLevelResponseDto` in `openapi.yaml`.
  static Map<String, Object?> fitStoredLevelJson({
    required int levelId,
    required int order,
    List<int> maxMoves = const <int>[2, 4, 6],
    List<int> maxTimeSeconds = const <int>[20, 40, 80],
    DateTime? updatedAt,
  }) => <String, Object?>{
    'schemaVersion': 1,
    'gameId': 'fit',
    'levelId': levelId,
    'order': order,
    'board': <String, Object?>{
      'shape': 'custom',
      'cells': <Map<String, int>>[
        <String, int>{'q': 0, 'r': 0},
        <String, int>{'q': 1, 'r': 0},
      ],
    },
    'fit': <String, Object?>{
      'pieces': <Map<String, Object?>>[
        <String, Object?>{
          'id': 1,
          'cells': <Map<String, int>>[
            <String, int>{'q': 0, 'r': 0},
            <String, int>{'q': 1, 'r': 0},
          ],
        },
      ],
      'scoring': <String, Object?>{
        'maxMoves': maxMoves,
        'maxTimeSeconds': maxTimeSeconds,
      },
    },
    'updatedAt': (updatedAt ?? t2).toUtc().toIso8601String(),
  };

  /// Matches `SortStoredLevelResponseDto` in `openapi.yaml`.
  static Map<String, Object?> sortStoredLevelJson({
    required int levelId,
    required int order,
    int goalsTarget = 3,
    int seed = 77,
    DateTime? updatedAt,
  }) => <String, Object?>{
    'schemaVersion': 1,
    'gameId': 'sort',
    'levelId': levelId,
    'order': order,
    'board': <String, Object?>{
      'shape': 'radius',
      'center': <String, int>{'q': 0, 'r': 0},
      'radius': 2,
    },
    'sort': <String, Object?>{
      'goalsTarget': goalsTarget,
      'seed': seed,
      'colors': <String>['red', 'blue'],
      'initialStacks': <Map<String, Object?>>[
        <String, Object?>{
          'cell': <String, int>{'q': 0, 'r': 0},
          'colors': <String>['red', 'red'],
        },
      ],
    },
    'updatedAt': (updatedAt ?? t2).toUtc().toIso8601String(),
  };

  static CachedLevelRecord fitCachedRecord({
    required int levelId,
    required int order,
    List<int> maxMoves = const <int>[2, 4, 6],
    DateTime? updatedAt,
  }) {
    final ts = (updatedAt ?? t2).toUtc();
    return CachedLevelRecord(
      gameId: 'fit',
      levelId: '$levelId',
      order: order,
      payloadJson: jsonEncode(
        fitStoredLevelJson(
          levelId: levelId,
          order: order,
          maxMoves: maxMoves,
          updatedAt: ts,
        ),
      ),
      updatedAt: ts,
    );
  }

  static CachedLevelRecord sortCachedRecord({
    required int levelId,
    required int order,
    int goalsTarget = 3,
    DateTime? updatedAt,
  }) {
    final ts = (updatedAt ?? t2).toUtc();
    return CachedLevelRecord(
      gameId: 'sort',
      levelId: '$levelId',
      order: order,
      payloadJson: jsonEncode(
        sortStoredLevelJson(
          levelId: levelId,
          order: order,
          goalsTarget: goalsTarget,
          updatedAt: ts,
        ),
      ),
      updatedAt: ts,
    );
  }

  static CachedLevelRecord hypotheticalFifthGameRecord({
    String levelId = '1',
    int order = 1,
    DateTime? updatedAt,
  }) {
    final ts = (updatedAt ?? t2).toUtc();
    return CachedLevelRecord(
      gameId: hypotheticalFifthGameId,
      levelId: levelId,
      order: order,
      payloadJson: jsonEncode(<String, Object?>{
        'schemaVersion': 1,
        'gameId': hypotheticalFifthGameId,
        'levelId': 1,
        'order': order,
        'updatedAt': ts.toIso8601String(),
      }),
      updatedAt: ts,
    );
  }
}
