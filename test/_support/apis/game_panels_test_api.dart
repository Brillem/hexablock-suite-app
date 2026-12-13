import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/l10n/app_localizations.dart';
import 'package:hexablock_suite/ui/game/game_dialogs.dart';
import 'package:hexablock_suite/ui/game/game_end_panels.dart';
import 'package:hexablock_suite/ui/game/game_hud.dart';
import 'package:hexablock_suite/ui/game/goal_reached_panel.dart';
import 'package:hexablock_suite/ui/theme/retro_theme.dart';

/// Testing API for the game dialogs: pause, restart, win and defeat.
///
/// Each panel is pumped alone in English and records what the player tapped.
final class GamePanelsTestApi {
  GamePanelsTestApi(this._tester);

  final WidgetTester _tester;
  final ValueNotifier<bool> _muted = ValueNotifier(false);
  final List<String> _taps = [];

  // --- GIVEN ---

  Future<GamePanelsTestApi> givenPauseMenu({
    String modeName = 'Hexa Lines',
    int score = 360,
    bool hasTutorial = true,
  }) async {
    await _pump(
      PauseMenu(
        modeName: modeName,
        score: score,
        hasTutorial: hasTutorial,
        muted: _muted,
        onToggleSound: () => _muted.value = !_muted.value,
        onChoice: (choice) => _taps.add(choice.name),
      ),
    );
    return this;
  }

  Future<GamePanelsTestApi> givenRestartConfirm({int score = 360}) async {
    await _pump(
      RestartConfirm(
        score: score,
        onCancel: () => _taps.add('cancel'),
        onConfirm: () => _taps.add('confirm'),
      ),
    );
    return this;
  }

  Future<GamePanelsTestApi> givenWinPanel({
    int score = 240,
    bool newBest = false,
    int? stars,
    bool withNext = true,
  }) async {
    await _pump(
      WinPanel(
        caption: 'Level 6',
        score: score,
        newBest: newBest,
        stars: stars,
        stats: const [
          GameStat(label: 'Moves', value: '3'),
          GameStat(label: 'Time', value: '0:24'),
        ],
        backLabel: 'LEVELS',
        onNext: withNext ? () => _taps.add('next') : null,
        onReplay: () => _taps.add('replay'),
        onBack: () => _taps.add('back'),
      ),
    );
    return this;
  }

  Future<GamePanelsTestApi> givenDefeatPanel({
    int score = 1480,
    bool newBest = false,
  }) async {
    await _pump(
      DefeatPanel(
        caption: 'Hexa Lines',
        reason: 'No piece fits on the board.',
        score: score,
        newBest: newBest,
        stats: const [
          GameStat(label: 'Moves', value: '63'),
          GameStat(label: 'PREVIOUS BEST', value: '1,240'),
        ],
        backLabel: 'HOME',
        onPlayAgain: () => _taps.add('playAgain'),
        onBack: () => _taps.add('back'),
      ),
    );
    return this;
  }

  Future<GamePanelsTestApi> givenGoalReachedPanel({int value = 256}) async {
    await _pump(
      GoalReachedPanel(
        value: value,
        onKeepPlaying: () => _taps.add('keepPlaying'),
      ),
    );
    return this;
  }

  // --- WHEN ---

  Future<GamePanelsTestApi> whenTapped(String key) async {
    final target = find.byKey(ValueKey(key));
    await _tester.ensureVisible(target);
    await _tester.tap(target, warnIfMissed: false);
    await _tester.pumpAndSettle();
    return this;
  }

  // --- THEN ---

  void thenShowsText(String text) =>
      expect(find.text(text), findsOneWidget, reason: 'expected "$text"');

  void thenHidesText(String text) => expect(find.text(text), findsNothing);

  void thenShows(String key) =>
      expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);

  void thenHides(String key) =>
      expect(find.byKey(ValueKey(key)), findsNothing, reason: key);

  void thenTapsWere(List<String> expected) => expect(_taps, expected);

  void thenSoundIsMuted(bool muted) => expect(_muted.value, muted);

  void thenSemanticsLabel(String label) =>
      expect(find.bySemanticsLabel(label), findsOneWidget);

  void dispose() => _muted.dispose();

  Future<void> _pump(Widget panel) async {
    await _tester.pumpWidget(
      MaterialApp(
        theme: RetroTheme.build(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: SingleChildScrollView(
              child: Padding(padding: const EdgeInsets.all(28), child: panel),
            ),
          ),
        ),
      ),
    );
    await _tester.pumpAndSettle();
  }
}
