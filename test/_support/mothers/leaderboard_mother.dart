import 'dart:convert';

import 'package:hexablock_suite/application/dtos/leaderboard_dtos.dart';

/// Object Mother producing backend JSON payloads and DTOs matching
/// `LeaderboardPageDto.ts`, `LeaderboardItemDto.ts`, and `openapi.yaml`.
final class LeaderboardMother {
  const LeaderboardMother._();

  static const String sampleToken = 'sample-leaderboard-jwt-token';
  static final DateTime sampleAchievedAt = DateTime.utc(2026, 10, 23, 18, 0);

  static LeaderboardPageDto linesPage({int total = 2}) => LeaderboardPageDto(
    gameId: 'lines',
    total: total,
    items: <LeaderboardItemDto>[
      LeaderboardItemDto(
        rank: 1,
        username: 'arcade_ace',
        achievedAt: sampleAchievedAt,
        bestScore: 5400,
      ),
      LeaderboardItemDto(
        rank: 2,
        username: 'retro_player',
        achievedAt: sampleAchievedAt,
        bestScore: 3100,
      ),
    ],
  );

  static LeaderboardPageDto fitPage({int levelId = 1, int total = 1}) =>
      LeaderboardPageDto(
        gameId: 'fit',
        levelId: levelId,
        total: total,
        items: <LeaderboardItemDto>[
          LeaderboardItemDto(
            rank: 1,
            username: 'fit_master',
            achievedAt: sampleAchievedAt,
            stars: 3,
          ),
        ],
      );

  static LeaderboardPageDto sortPage({int levelId = 2, int total = 1}) =>
      LeaderboardPageDto(
        gameId: 'sort',
        levelId: levelId,
        total: total,
        items: <LeaderboardItemDto>[
          LeaderboardItemDto(
            rank: 1,
            username: 'sort_pro',
            achievedAt: sampleAchievedAt,
            bestMoves: 8,
          ),
        ],
      );

  static LeaderboardPageDto emptyPage({
    String gameId = 'lines',
    int? levelId,
  }) => LeaderboardPageDto(
    gameId: gameId,
    levelId: levelId,
    total: 0,
    items: const <LeaderboardItemDto>[],
  );

  static Map<String, Object?> backendLinesPageJson() => <String, Object?>{
    'gameId': 'lines',
    'total': 2,
    'items': <Map<String, Object?>>[
      <String, Object?>{
        'rank': 1,
        'username': 'arcade_ace',
        'achievedAt': sampleAchievedAt.toIso8601String(),
        'bestScore': 5400,
      },
      <String, Object?>{
        'rank': 2,
        'username': 'retro_player',
        'achievedAt': sampleAchievedAt.toIso8601String(),
        'bestScore': 3100,
      },
    ],
  };

  static Map<String, Object?> backendFitPageJson({int levelId = 1}) =>
      <String, Object?>{
        'gameId': 'fit',
        'levelId': levelId,
        'total': 1,
        'items': <Map<String, Object?>>[
          <String, Object?>{
            'rank': 1,
            'username': 'fit_master',
            'achievedAt': sampleAchievedAt.toIso8601String(),
            'stars': 3,
          },
        ],
      };

  static Map<String, Object?> backendSortPageJson({int levelId = 2}) =>
      <String, Object?>{
        'gameId': 'sort',
        'levelId': levelId,
        'total': 1,
        'items': <Map<String, Object?>>[
          <String, Object?>{
            'rank': 1,
            'username': 'sort_pro',
            'achievedAt': sampleAchievedAt.toIso8601String(),
            'bestMoves': 8,
          },
        ],
      };

  static String unauthorizedErrorJson() => jsonEncode(<String, Object?>{
    'error': <String, Object?>{
      'code': 'UNAUTHORIZED',
      'message': 'A valid token is required.',
    },
  });

  static String levelNotFoundErrorJson() => jsonEncode(<String, Object?>{
    'error': <String, Object?>{
      'code': 'LEVEL_NOT_FOUND',
      'message': "Level 'fit-99' does not exist.",
    },
  });

  static String validationErrorJson() => jsonEncode(<String, Object?>{
    'error': <String, Object?>{
      'code': 'VALIDATION_ERROR',
      'message': 'The request is not valid.',
    },
  });
}
