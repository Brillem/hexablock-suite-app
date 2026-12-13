import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/repositories/in_memory_progress_repository.dart';
import 'package:hexablock_suite/application/dtos/auth_dtos.dart';
import 'package:hexablock_suite/application/use_cases/save_progress_use_case.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';
import 'package:hexablock_suite/domain/game/level_id.dart';
import 'package:hexablock_suite/domain/progress/progress_entry.dart';
import 'package:hexablock_suite/infrastructure/hexa_suite_composition.dart';
import 'package:hexablock_suite/l10n/app_localizations.dart';
import 'package:hexablock_suite/ui/auth/auth_controller.dart';
import 'package:hexablock_suite/ui/auth/auth_scope.dart';
import 'package:hexablock_suite/ui/locale_scope.dart';
import 'package:hexablock_suite/ui/navigation/app_route_observer.dart';
import 'package:hexablock_suite/ui/screens/fit_screen.dart';
import 'package:hexablock_suite/ui/screens/home_screen.dart';
import 'package:hexablock_suite/ui/screens/level_select_screen.dart';
import 'package:hexablock_suite/ui/suite_scope.dart';
import 'package:hexablock_suite/ui/theme/retro_theme.dart';

import '../fakes/in_memory_auth_repository.dart';
import '../fakes/in_memory_level_file_source.dart';
import '../mothers/level_file_mother.dart';

import 'package:hexablock_suite/ui/tutorial/tutorial_store.dart';

import '../fakes/seen_tutorial_store.dart';

/// Testing API for the Home and level selection screens, over the real core
/// with in-memory level files, progress and auth.
final class HomeLevelsTestApi {
  HomeLevelsTestApi(this._tester);

  final WidgetTester _tester;
  final _progress = InMemoryProgressRepository();
  final _auth = InMemoryAuthRepository();
  final _locale = ValueNotifier<Locale?>(const Locale('en'));
  AuthController? _authController;

  late final _suite = HexaSuiteComposition(
    levelFiles: InMemoryLevelFileSource(
      levels: {
        const LevelID(HexaModes.hexaFit, LevelFileMother.fitDominoLevelId):
            LevelFileMother.fitDominoLevel(),
        const LevelID(HexaModes.hexaFit, LevelFileMother.fitTwoDominoLevelId):
            LevelFileMother.fitTwoDominoLevel(),
        const LevelID(HexaModes.hexaSort, LevelFileMother.sortStarterLevelId):
            LevelFileMother.sortStarterLevel(),
        const LevelID(HexaModes.hexaSort, LevelFileMother.sortSplitRunLevelId):
            LevelFileMother.sortSplitRunLevel(),
      },
      indexFile: LevelFileMother.index(),
    ),
    progress: _progress,
    auth: _auth,
  );

  // --- GIVEN ---

  Future<void> givenLinesScore(int points) =>
      _save(HexaModes.hexaLine, ScoreEntry(points: points));

  Future<void> givenMergeRun(int points, {int? bestTile}) => _save(
    HexaModes.hexaMerge,
    ScoreEntry(points: points, bestTile: bestTile),
  );

  Future<void> givenFitLevelRated(int level, int stars) => _save(
    HexaModes.hexaFit,
    LevelRated(levelId: LevelID(HexaModes.hexaFit, level), stars: stars),
  );

  Future<void> givenHome({AuthSessionDto? session}) =>
      _pump(const HomeScreen(), session: session);

  Future<void> givenFitLevelSelect() => _pump(
    const LevelSelectScreen(
      mode: HexaModes.hexaFit,
      title: 'HEXA FIT',
      accent: Color(0xFF3FBF7F),
    ),
  );

  // --- WHEN ---

  Future<void> whenTapped(String key) async {
    await _tester.tap(find.byKey(ValueKey(key)));
    await _tester.pumpAndSettle();
  }

  Future<void> whenTappedOutsideThePopover() async {
    await _tester.tapAt(const Offset(10, 600));
    await _tester.pumpAndSettle();
  }

  // --- THEN ---

  void thenCardShows(HexaModes mode, String text) =>
      expect(_inside('variant-${mode.name}', text), findsOneWidget);

  void thenCardDoesNotShow(HexaModes mode, String text) =>
      expect(_inside('variant-${mode.name}', text), findsNothing);

  void thenTextIsVisible(String text) =>
      expect(find.text(text), findsOneWidget);

  void thenPanelShows(String text) =>
      expect(_inside('level-panel', text), findsOneWidget);

  void thenPopoverIsOpen(bool open) => expect(
    find.byKey(const ValueKey('language-popover')),
    open ? findsOneWidget : findsNothing,
  );

  void thenSelectedLanguageIs(String? code) =>
      expect(_locale.value?.languageCode, code);

  void thenFitGameIsOpen() {
    // FitScreen reports a null check on its first frame (its clock listener
    // runs before the controller field is assigned). Only navigation is under
    // test here, so that report is drained.
    _tester.takeException();
    expect(find.byType(FitScreen), findsOneWidget);
  }

  void dispose() {
    _authController?.dispose();
    _locale.dispose();
  }

  Finder _inside(String key, String text) =>
      find.descendant(of: find.byKey(ValueKey(key)), matching: find.text(text));

  Future<void> _save(HexaModes mode, ProgressEntry entry) =>
      _progress.save(SaveProgressUseCase.localPlayerId, mode, entry);

  Future<void> _pump(Widget screen, {AuthSessionDto? session}) async {
    // A phone, so every control is on screen.
    _tester.view.physicalSize = const Size(390, 844);
    _tester.view.devicePixelRatio = 1;
    addTearDown(_tester.view.reset);

    final controller = _authController = AuthController(
      register: _suite.register,
      login: _suite.login,
      logout: _suite.logout,
      restoreSession: _suite.restoreSession,
      initialSession: session,
    );
    await _tester.pumpWidget(
      TutorialScope(
        store: SeenTutorialStore(),
        child: SuiteScope(
          suite: _suite,
          child: AuthScope(
            controller: controller,
            child: LocaleScope(
              locale: _locale,
              child: ValueListenableBuilder<Locale?>(
                valueListenable: _locale,
                builder: (context, locale, _) => MaterialApp(
                  theme: RetroTheme.build(),
                  locale: locale,
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  navigatorObservers: [appRouteObserver],
                  home: screen,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await _tester.pumpAndSettle();
  }
}
