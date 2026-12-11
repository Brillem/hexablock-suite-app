import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/repositories/in_memory_progress_repository.dart';
import 'package:hexablock_suite/application/dtos/command_dtos.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';
import 'package:hexablock_suite/domain/game/level_id.dart';
import 'package:hexablock_suite/infrastructure/hexa_suite_composition.dart';
import 'package:hexablock_suite/l10n/app_localizations.dart';
import 'package:hexablock_suite/ui/board/cell_visual.dart';
import 'package:hexablock_suite/ui/board/hex_board.dart';
import 'package:hexablock_suite/ui/navigation/app_route_observer.dart';
import 'package:hexablock_suite/ui/screens/tray_game_screen.dart';
import 'package:hexablock_suite/ui/suite_scope.dart';
import 'package:hexablock_suite/ui/theme/retro_theme.dart';
import 'package:hexablock_suite/ui/tutorial/tutorial_store.dart';

import '../fakes/in_memory_level_file_source.dart';
import '../fakes/seen_tutorial_store.dart';

/// Testing API for [TrayGameScreen] Sort playback animations over the real
/// game core with in-memory level files.
final class TrayGameScreenTestApi {
  TrayGameScreenTestApi(this._tester);

  final WidgetTester _tester;

  static const _levelId = 1;
  static const mixedCell = '0,0';
  static const blueSourceCell = '1,0';
  static const redNeighborCell = '-1,0';
  static const farCell = '-2,2';

  static String _mixedCascadeLevel() => jsonEncode({
    'schemaVersion': 1,
    'gameId': 'sort',
    'levelId': _levelId,
    'order': 1,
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
          'colors': [
            'red',
            'red',
            'blue',
            'blue',
            'blue',
            'blue',
            'blue',
            'blue',
            'blue',
            'blue',
            'blue',
          ],
        },
        {
          'cell': {'q': 1, 'r': 0},
          'colors': ['blue', 'blue'],
        },
        {
          'cell': {'q': -1, 'r': 0},
          'colors': ['red', 'red', 'red'],
        },
      ],
    },
  });

  // --- GIVEN ---

  Future<TrayGameScreenTestApi> givenASortLevelWithMixedStackCascade() async {
    _tester.view.physicalSize = const Size(800, 1200);
    _tester.view.devicePixelRatio = 1;
    addTearDown(_tester.view.reset);

    final suite = HexaSuiteComposition(
      levelFiles: InMemoryLevelFileSource(
        levels: {
          const LevelID(HexaModes.hexaSort, _levelId): _mixedCascadeLevel(),
        },
        indexFile: jsonEncode({
          'fit': const <int>[],
          'sort': [_levelId],
        }),
      ),
      progress: InMemoryProgressRepository(),
    );

    await _tester.pumpWidget(
      TutorialScope(
        store: SeenTutorialStore(),
        child: SuiteScope(
          suite: suite,
          child: MaterialApp(
            theme: RetroTheme.build(),
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            navigatorObservers: [appRouteObserver],
            home: TrayGameScreen(
              title: 'HEXA SORT',
              modeName: 'Hexa Sort',
              accent: const Color(0xFF2F7DE1),
              inLevel: true,
              level: const LevelID(HexaModes.hexaSort, _levelId),
              start: (s) => s.startLevel.execute(
                StartLevelCommand(
                  levelId: const LevelID(HexaModes.hexaSort, _levelId),
                ),
              ),
              stats: (_) => const [],
            ),
          ),
        ),
      ),
    );
    await _tester.pumpAndSettle();
    return this;
  }

  // --- WHEN ---

  /// Places the first tray piece on [farCell] and advances playback to right
  /// after `StackCompletedDto` finishes its completion pause so the exposed
  /// lower layer is actively cascading.
  Future<TrayGameScreenTestApi>
  whenMoveTriggersMixedCompletionAndPlaybackAdvances() async {
    _mainBoard.onTapCell!(farCell);
    await _tester.pump();
    await _tester.pump();
    // Finish 1 blue chip flight (110ms), then completion pause (220ms), then
    // advance into the first exposed red chip flight (50ms).
    await _tester.pump(const Duration(milliseconds: 120));
    await _tester.pump(const Duration(milliseconds: 230));
    await _tester.pump(const Duration(milliseconds: 50));
    return this;
  }

  Future<TrayGameScreenTestApi> whenPlaybackFinishes() async {
    await _tester.pumpAndSettle();
    return this;
  }

  // --- THEN ---

  HexBoard get _mainBoard => _tester.widget<HexBoard>(
    find.byWidgetPredicate((w) => w is HexBoard && w.onTapCell != null),
  );

  TrayGameScreenTestApi
  thenLowerLayerRemainsVisibleAndCascadesDuringPlayback() {
    final board = _mainBoard;
    expect(
      board.cells[mixedCell]?.stack,
      [CellPalette.named('red')],
      reason:
          'Lower red chip should stay visible on $mixedCell during playback',
    );
    expect(
      board.flying,
      isNotNull,
      reason: 'Exposed lower red chip should animate toward $redNeighborCell',
    );
    expect(
      (board.flying!.from, board.flying!.to, board.flying!.color),
      (mixedCell, redNeighborCell, CellPalette.named('red')),
    );
    return this;
  }

  TrayGameScreenTestApi thenFinalBoardReflectsCompletedCascade() {
    final board = _mainBoard;
    expect(board.cells[mixedCell], isNull);
    expect(
      board.cells[redNeighborCell]?.stack,
      List.filled(5, CellPalette.named('red')),
    );
    return this;
  }
}
