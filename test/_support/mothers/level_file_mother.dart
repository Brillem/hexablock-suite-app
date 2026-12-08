import 'dart:convert';

/// Level files in the backend contract format, valid by construction.
abstract final class LevelFileMother {
  /// A two-cell figure filled by one domino: one move wins it.
  static const fitDominoLevelId = 1;

  /// A four-cell figure filled by two dominoes: one move leaves it unfinished.
  static const fitTwoDominoLevelId = 2;

  /// A Sort level with one red stack already on the board.
  static const sortStarterLevelId = 1;

  static const sortInitialStackCell = '1,0';

  static String fitDominoLevel() => jsonEncode({
    'schemaVersion': 1,
    'gameId': 'fit',
    'levelId': fitDominoLevelId,
    'order': 1,
    'board': {
      'shape': 'custom',
      'cells': [
        {'q': 0, 'r': 0},
        {'q': 1, 'r': 0},
      ],
    },
    'fit': {
      'pieces': [
        {
          'id': 1,
          'cells': [
            {'q': 0, 'r': 0},
            {'q': 1, 'r': 0},
          ],
        },
      ],
      'scoring': {
        'maxMoves': [1, 2, 3],
        'maxTimeSeconds': [10, 20, 30],
      },
    },
  });

  static String fitTwoDominoLevel() => jsonEncode({
    'schemaVersion': 1,
    'gameId': 'fit',
    'levelId': fitTwoDominoLevelId,
    'order': 2,
    'board': {
      'shape': 'custom',
      'cells': [
        {'q': 0, 'r': 0},
        {'q': 1, 'r': 0},
        {'q': 2, 'r': 0},
        {'q': 3, 'r': 0},
      ],
    },
    'fit': {
      'pieces': [
        for (final id in [1, 2])
          {
            'id': id,
            'cells': [
              {'q': 0, 'r': 0},
              {'q': 1, 'r': 0},
            ],
          },
      ],
      'scoring': {
        'maxMoves': [2, 3, 4],
        'maxTimeSeconds': [10, 20, 30],
      },
    },
  });

  static String sortStarterLevel() => jsonEncode({
    'schemaVersion': 1,
    'gameId': 'sort',
    'levelId': sortStarterLevelId,
    'order': 1,
    'board': {
      'shape': 'radius',
      'center': {'q': 0, 'r': 0},
      'radius': 2,
    },
    'sort': {
      'goalsTarget': 2,
      'seed': 7,
      'colors': ['red', 'blue'],
      'initialStacks': [
        {
          'cell': {'q': 1, 'r': 0},
          'colors': ['red', 'red', 'red'],
        },
      ],
    },
  });

  static String index() => jsonEncode({
    'fit': [fitDominoLevelId, fitTwoDominoLevelId],
    'sort': [sortStarterLevelId],
  });
}
