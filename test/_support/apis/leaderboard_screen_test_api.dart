import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/aspects/authenticated_command_authorization.dart';
import 'package:hexablock_suite/application/aspects/authorized_command_handler.dart';
import 'package:hexablock_suite/application/dtos/auth_dtos.dart';
import 'package:hexablock_suite/application/dtos/leaderboard_dtos.dart';
import 'package:hexablock_suite/application/use_cases/auth/login_use_case.dart';
import 'package:hexablock_suite/application/use_cases/auth/logout_use_case.dart';
import 'package:hexablock_suite/application/use_cases/auth/register_use_case.dart';
import 'package:hexablock_suite/application/use_cases/auth/restore_session_use_case.dart';
import 'package:hexablock_suite/application/use_cases/get_leaderboard_use_case.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';
import 'package:hexablock_suite/l10n/app_localizations.dart';
import 'package:hexablock_suite/ui/auth/auth_controller.dart';
import 'package:hexablock_suite/ui/screens/leaderboard_screen.dart';
import 'package:hexablock_suite/ui/theme/retro_theme.dart';
import 'package:hexablock_suite/ui/widgets/pixel_icon.dart';

import '../fakes/in_memory_auth_repository.dart';
import '../fakes/in_memory_leaderboard_repository.dart';

/// Testing API driving [LeaderboardScreen] with in-memory auth and leaderboard doubles.
final class LeaderboardScreenTestApi {
  LeaderboardScreenTestApi(this._tester);

  final WidgetTester _tester;
  final InMemoryAuthRepository _authRepository = InMemoryAuthRepository();
  final InMemoryLeaderboardRepository _leaderboardRepository =
      InMemoryLeaderboardRepository();
  late AuthController _authController;

  // --- GIVEN ---

  Future<LeaderboardScreenTestApi> givenGuestLeaderboardScreen() async {
    _authController = _buildAuthController();
    await _pumpScreen();
    return this;
  }

  Future<LeaderboardScreenTestApi> givenSignedInLeaderboardScreen({
    required AuthSessionDto session,
    Map<HexaModes, LeaderboardPageDto>? pagesByMode,
    LeaderboardFailure? failure,
  }) async {
    _authRepository.stubSuccessSession(session);
    await _authRepository.login(
      AuthCredentialsDto(username: session.username, password: 'seeded-pass'),
    );
    if (pagesByMode != null) {
      for (final entry in pagesByMode.entries) {
        _leaderboardRepository.stubPage(entry.key, entry.value);
      }
    }
    if (failure != null) {
      _leaderboardRepository.stubFailure(failure);
    }
    _authController = _buildAuthController(initialSession: session);
    await _pumpScreen();
    return this;
  }

  // --- WHEN ---

  Future<LeaderboardScreenTestApi> whenScreenLoads() async {
    await _tester.pumpAndSettle();
    return this;
  }

  Future<LeaderboardScreenTestApi> whenModeIsSelected(HexaModes mode) async {
    await _tester.tap(find.byKey(ValueKey('leaderboard-mode-${mode.name}')));
    await _tester.pumpAndSettle();
    return this;
  }

  Future<LeaderboardScreenTestApi> whenRetryIsTappedAfterRecovery({
    required HexaModes mode,
    required LeaderboardPageDto recoveredPage,
  }) async {
    _leaderboardRepository.stubPage(mode, recoveredPage);
    await _tester.tap(find.byKey(const ValueKey('leaderboard-retry-button')));
    await _tester.pumpAndSettle();
    return this;
  }

  // --- THEN ---

  void thenSignInPromptAndButtonAreVisible() {
    expect(
      find.byKey(const ValueKey('leaderboard-auth-required')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('leaderboard-sign-in-button')),
      findsOneWidget,
    );
  }

  void thenLevelSelectorIsHidden() {
    expect(
      find.byKey(const ValueKey('leaderboard-level-selector')),
      findsNothing,
    );
  }

  void thenLevelSelectorIsVisible() {
    expect(
      find.byKey(const ValueKey('leaderboard-level-selector')),
      findsOneWidget,
    );
  }

  void thenRowDisplaysUsernameAndText({
    required int rank,
    required String expectedUsername,
    String? expectedMetricText,
  }) {
    final row = find.byKey(ValueKey('leaderboard-row-$rank'));
    expect(row, findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.text(expectedUsername)),
      findsOneWidget,
    );
    if (expectedMetricText != null) {
      expect(
        find.descendant(of: row, matching: find.text(expectedMetricText)),
        findsOneWidget,
      );
    }
  }

  void thenRowDisplaysStarIcons({
    required int rank,
    int expectedFilledStars = 3,
  }) {
    final row = find.byKey(ValueKey('leaderboard-row-$rank'));
    expect(row, findsOneWidget);
    expect(
      find.descendant(
        of: row,
        matching: find.byWidgetPredicate(
          (widget) => widget is PixelIcon && widget.icon == Icons.star_rounded,
        ),
      ),
      findsNWidgets(expectedFilledStars),
    );
  }

  void thenPodiumIsVisible() {
    expect(find.byKey(const ValueKey('leaderboard-podium')), findsOneWidget);
  }

  void thenOwnRowIsPinned(String expectedLabel) {
    final row = find.byKey(const ValueKey('leaderboard-own-row'));
    expect(
      find.descendant(of: row, matching: find.text(expectedLabel)),
      findsOneWidget,
    );
  }

  void thenOwnRowIsAbsent() {
    expect(find.byKey(const ValueKey('leaderboard-own-row')), findsNothing);
  }

  void thenEmptyStateIsVisible() {
    expect(
      find.byKey(const ValueKey('leaderboard-empty-panel')),
      findsOneWidget,
    );
  }

  void thenErrorPanelWithRetryIsVisible() {
    expect(
      find.byKey(const ValueKey('leaderboard-error-panel')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('leaderboard-retry-button')),
      findsOneWidget,
    );
  }

  void dispose() {
    _authController.dispose();
  }

  AuthController _buildAuthController({AuthSessionDto? initialSession}) =>
      AuthController(
        register: RegisterUseCase(_authRepository),
        login: LoginUseCase(_authRepository),
        logout: LogoutUseCase(_authRepository),
        restoreSession: RestoreSessionUseCase(_authRepository),
        initialSession: initialSession,
      );

  Future<void> _pumpScreen() async {
    final handler = AuthorizedCommandHandler(
      GetLeaderboardUseCase(_leaderboardRepository),
      AuthenticatedCommandAuthorization<GetLeaderboardCommand>(_authRepository),
    );
    await _tester.pumpWidget(
      MaterialApp(
        theme: RetroTheme.build(),
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: LeaderboardScreen(
          leaderboardHandler: handler,
          authController: _authController,
          availableLevelIds: (_) async => const <int>[1, 2, 3],
        ),
      ),
    );
    await _tester.pumpAndSettle();
  }
}
