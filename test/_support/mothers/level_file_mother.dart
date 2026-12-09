import 'dart:convert';

/// Level files in the backend contract format, valid by construction.
abstract final class LevelFileMother {
  /// A two-cell figure filled by one domino: one move wins it.
  static const fitDominoLevelId = 1;

  /// A four-cell figure filled by two dominoes: one move leaves it unfinished.
  static const fitTwoDominoLevelId = 2;

  /// A five-cell row with two dominoes: both fit and the figure stays open.
  /// It is left out of the index so the level lists keep two Fit levels.
  static const fitOpenRowLevelId = 3;

  /// A Sort level with one red stack already on the board.
  static const sortStarterLevelId = 1;

  static const sortInitialStackCell = '1,0';

  /// A Sort level whose two neighbor stacks complete one when they meet.
  static const sortSplitRunLevelId = 2;

  /// Blue at the bottom, four reds on top.
  static const sortMixedStackCell = '0,0';

  /// Six reds: with the four from [sortMixedStackCell] they fill a stack.
  static const sortRedStackCell = '1,0';

  /// Far from both stacks, so the placed piece touches neither.
  static const sortFarCell = '-2,2';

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

  static String fitOpenRowLevel() => jsonEncode({
    'schemaVersion': 1,
    'gameId': 'fit',
    'levelId': fitOpenRowLevelId,
    'order': 3,
    'board': {
      'shape': 'custom',
      'cells': [
        for (var q = 0; q < 5; q++) {'q': q, 'r': 0},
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

  static String sortSplitRunLevel() => jsonEncode({
    'schemaVersion': 1,
    'gameId': 'sort',
    'levelId': sortSplitRunLevelId,
    'order': 2,
    'board': {
      'shape': 'radius',
      'center': {'q': 0, 'r': 0},
      'radius': 2,
    },
    'sort': {
      'goalsTarget': 3,
      'seed': 7,
      'colors': ['red', 'blue'],
      'initialStacks': [
        {
          'cell': {'q': 0, 'r': 0},
          'colors': ['blue', 'red', 'red', 'red', 'red'],
        },
        {
          'cell': {'q': 1, 'r': 0},
          'colors': ['red', 'red', 'red', 'red', 'red', 'red'],
        },
      ],
    },
  });

  static String index() => jsonEncode({
    'fit': [fitDominoLevelId, fitTwoDominoLevelId],
    'sort': [sortStarterLevelId, sortSplitRunLevelId],
  });
}
