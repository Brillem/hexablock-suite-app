import 'package:hexablock_suite/application/dtos/sync_progress_dtos.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';
import 'package:hexablock_suite/domain/game/level_id.dart';
import 'package:hexablock_suite/domain/progress/progress_entry.dart';

/// Object Mother producing domain [ProgressEntry] fixtures and backend JSON
/// payloads matching `openapi.yaml` and `ProgressRecordDto.ts`.
final class ProgressSyncMother {
  const ProgressSyncMother._();

  static const String sampleToken = 'sample-sync-jwt-token';
  static const String hypotheticalFifthGameId = 'blast';
  static final DateTime sampleTimestamp = DateTime.utc(2026, 10, 23, 14, 30);

  static ScoreEntry linesScore(int points) => ScoreEntry(points: points);

  static ScoreEntry mergeScore(int points, {int? bestTile}) =>
      ScoreEntry(points: points, bestTile: bestTile);

  static LevelRated fitLevelStars({required int levelId, required int stars}) =>
      LevelRated(levelId: LevelID(HexaModes.hexaFit, levelId), stars: stars);

  static LevelCompleted sortLevelMoves({
    required int levelId,
    required int moves,
  }) => LevelCompleted(
    levelId: LevelID(HexaModes.hexaSort, levelId),
    moves: moves,
  );

  static RemoteGameProgressDto remoteScoreRecord({
    String gameId = 'lines',
    required int bestScore,
    int? bestTile,
    DateTime? achievedAt,
  }) => RemoteGameProgressDto(
    gameId: gameId,
    entries: <ProgressEntry>[ScoreEntry(points: bestScore, bestTile: bestTile)],
    updatedAt: achievedAt ?? sampleTimestamp,
  );

  static RemoteGameProgressDto remoteFitRecord({
    required Map<int, int> starsByLevel,
    DateTime? achievedAt,
  }) => RemoteGameProgressDto(
    gameId: 'fit',
    entries: starsByLevel.entries
        .map(
          (entry) => LevelRated(
            levelId: LevelID(HexaModes.hexaFit, entry.key),
            stars: entry.value,
          ),
        )
        .toList(growable: false),
    updatedAt: achievedAt ?? sampleTimestamp,
  );

  static RemoteGameProgressDto remoteSortRecord({
    required Map<int, int> movesByLevel,
    DateTime? achievedAt,
  }) => RemoteGameProgressDto(
    gameId: 'sort',
    entries: movesByLevel.entries
        .map(
          (entry) => LevelCompleted(
            levelId: LevelID(HexaModes.hexaSort, entry.key),
            moves: entry.value,
          ),
        )
        .toList(growable: false),
    updatedAt: achievedAt ?? sampleTimestamp,
  );

  /// Matches `GET /progress` response array in `openapi.yaml`.
  static List<Map<String, Object?>> backendAllProgressJson({
    int? linesBestScore = 2400,
    int? mergeBestScore,
    List<Map<String, Object?>>? fitLevels,
    List<Map<String, Object?>>? sortLevels,
  }) => <Map<String, Object?>>[
    <String, Object?>{
      'gameId': 'lines',
      'bestScore': linesBestScore,
      'achievedAt': linesBestScore == null ? null : '2026-10-23T14:30:00.000Z',
    },
    <String, Object?>{
      'gameId': 'merge',
      'bestScore': mergeBestScore,
      'achievedAt': mergeBestScore == null ? null : '2026-10-23T14:35:00.000Z',
    },
    <String, Object?>{
      'gameId': 'fit',
      'levels':
          fitLevels ??
          <Map<String, Object?>>[
            <String, Object?>{
              'levelId': 1,
              'stars': 3,
              'achievedAt': '2026-10-23T14:40:00.000Z',
            },
          ],
    },
    <String, Object?>{
      'gameId': 'sort',
      'levels':
          sortLevels ??
          <Map<String, Object?>>[
            <String, Object?>{
              'levelId': 2,
              'bestMoves': 9,
              'achievedAt': '2026-10-23T14:45:00.000Z',
            },
          ],
    },
  ];

  /// Matches `GET /progress/lines` or `POST /progress/lines/entries` response.
  static Map<String, Object?> backendScoreRecordJson({
    String gameId = 'lines',
    required int? bestScore,
  }) => <String, Object?>{
    'gameId': gameId,
    'bestScore': bestScore,
    'achievedAt': bestScore == null ? null : '2026-10-23T15:00:00.000Z',
  };

  /// Matches the `MergeRecord` returned for `gameId` `merge`.
  static Map<String, Object?> backendMergeRecordJson({
    required int? bestScore,
    required int? bestTile,
  }) => <String, Object?>{
    ...backendScoreRecordJson(gameId: 'merge', bestScore: bestScore),
    'bestTile': bestTile,
  };

  /// Matches `POST /progress/fit/entries` response.
  static Map<String, Object?> backendFitRecordJson({
    required int levelId,
    required int stars,
  }) => <String, Object?>{
    'gameId': 'fit',
    'levels': <Map<String, Object?>>[
      <String, Object?>{
        'levelId': levelId,
        'stars': stars,
        'achievedAt': '2026-10-23T15:05:00.000Z',
      },
    ],
  };

  /// Matches `POST /progress/sort/entries` response.
  static Map<String, Object?> backendSortRecordJson({
    required int levelId,
    required int bestMoves,
  }) => <String, Object?>{
    'gameId': 'sort',
    'levels': <Map<String, Object?>>[
      <String, Object?>{
        'levelId': levelId,
        'bestMoves': bestMoves,
        'achievedAt': '2026-10-23T15:10:00.000Z',
      },
    ],
  };
}
