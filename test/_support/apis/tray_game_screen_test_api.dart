import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;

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
import 'package:hexablock_suite/ui/board/piece_preview.dart';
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
  TestGesture? _mouse;
  Map<String, Color> _ghostDuringDrag = const {};
  Map<String, Color> _ghostDuringNextDrag = const {};
  int _filledCountBeforeDrop = 0;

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

  Future<TrayGameScreenTestApi> givenALinesGame({int seed = 7}) async {
    _tester.view.physicalSize = const Size(800, 1200);
    _tester.view.devicePixelRatio = 1;
    addTearDown(_tester.view.reset);

    final suite = HexaSuiteComposition(
      levelFiles: InMemoryLevelFileSource(
        levels: const {},
        indexFile: jsonEncode({'fit': const <int>[], 'sort': const <int>[]}),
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
              title: 'HEXA LINES',
              modeName: 'Hexa Lines',
              accent: const Color(0xFFE05A47),
              start: (s) => s.startRun.execute(
                StartRunCommand<Object>(
                  mode: HexaModes.hexaLine,
                  options: LinesOptionsDto(seed: seed),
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

  Future<TestGesture> _ensureMouse(Offset location) async {
    final existing = _mouse;
    if (existing != null) {
      await existing.moveTo(location);
      await _tester.pump();
      return existing;
    }
    final mouse = await _tester.createGesture(kind: PointerDeviceKind.mouse);
    _mouse = mouse;
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: location);
    await _tester.pump();
    return mouse;
  }

  /// Drags the first tray piece onto [targetCell] with a mouse pointer, drops
  /// it, and emits a mouse hover event on the same cell (reproducing Web).
  Future<TrayGameScreenTestApi>
  whenFirstPieceIsDroppedWithMouseAndCursorStaysOver(String targetCell) async {
    _filledCountBeforeDrop = _mainBoard.cells.length;
    final start = _tester.getCenter(find.byType(PiecePreview).first);
    final boardKey = _mainBoard.key! as GlobalKey;
    final target = HexBoard.cellGeometry(boardKey, targetCell)!.center;
    final mouse = await _ensureMouse(start);
    await mouse.down(start);
    await mouse.moveBy(const Offset(0, -24));
    await _tester.pump();
    await mouse.moveTo(target);
    await _tester.pump();
    _ghostDuringDrag = Map.of(_mainBoard.ghost);
    await mouse.up();
    await _tester.pumpAndSettle();
    await mouse.moveTo(target + const Offset(1, 0));
    await _tester.pump();
    return this;
  }

  /// Starts dragging the next first tray piece onto [targetCell] with a mouse
  /// pointer and then cancels the drag outside the board.
  Future<TrayGameScreenTestApi> whenNextPieceIsDraggedWithMouseOverAndCanceled(
    String targetCell,
  ) async {
    final start = _tester.getCenter(find.byType(PiecePreview).first);
    final boardKey = _mainBoard.key! as GlobalKey;
    final target = HexBoard.cellGeometry(boardKey, targetCell)!.center;
    final mouse = await _ensureMouse(start);
    await mouse.down(start);
    await mouse.moveBy(const Offset(0, -24));
    await _tester.pump();
    await mouse.moveTo(target);
    await _tester.pump();
    _ghostDuringNextDrag = Map.of(_mainBoard.ghost);
    await mouse.moveTo(start);
    await _tester.pump();
    await mouse.up();
    await _tester.pumpAndSettle();
    return this;
  }

  /// Drags the first tray piece onto [targetCell] with a touch pointer and
  /// releases it.
  Future<TrayGameScreenTestApi> whenFirstPieceIsDroppedWithTouchOn(
    String targetCell,
  ) async {
    _filledCountBeforeDrop = _mainBoard.cells.length;
    final start = _tester.getCenter(find.byType(PiecePreview).first);
    final boardKey = _mainBoard.key! as GlobalKey;
    final target = HexBoard.cellGeometry(boardKey, targetCell)!.center;
    final touch = await _tester.startGesture(
      start,
      kind: PointerDeviceKind.touch,
    );
    await touch.moveBy(const Offset(0, -24));
    await _tester.pump();
    await touch.moveTo(target);
    await _tester.pump();
    _ghostDuringDrag = Map.of(_mainBoard.ghost);
    await touch.up();
    await _tester.pumpAndSettle();
    return this;
  }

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

  TrayGameScreenTestApi thenGhostWasVisibleDuringDragAndClearedAfterDrop() {
    expect(
      _ghostDuringDrag,
      isNotEmpty,
      reason: 'Ghost preview should be rendered while dragging a piece',
    );
    expect(
      _mainBoard.cells.length,
      greaterThan(_filledCountBeforeDrop),
      reason: 'Dropped piece should be placed on the board',
    );
    expect(
      _mainBoard.ghost,
      isEmpty,
      reason: 'No ghost preview should remain or appear for the next piece after drop',
    );
    return this;
  }

  TrayGameScreenTestApi thenNextPieceGhostAppearsOnlyWhileDragging() {
    expect(
      _ghostDuringNextDrag,
      isNotEmpty,
      reason:
          'Ghost preview should appear once the user starts dragging piece 2',
    );
    expect(
      _mainBoard.ghost,
      isEmpty,
      reason: 'Ghost preview should clear once the drag is canceled',
    );
    return this;
  }
}
