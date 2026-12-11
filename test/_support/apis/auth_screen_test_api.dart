import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/dtos/auth_dtos.dart';
import 'package:hexablock_suite/application/use_cases/auth/login_use_case.dart';
import 'package:hexablock_suite/application/use_cases/auth/logout_use_case.dart';
import 'package:hexablock_suite/application/use_cases/auth/register_use_case.dart';
import 'package:hexablock_suite/application/use_cases/auth/restore_session_use_case.dart';
import 'package:hexablock_suite/l10n/app_localizations.dart';
import 'package:hexablock_suite/ui/auth/auth_controller.dart';
import 'package:hexablock_suite/ui/screens/auth_screen.dart';
import 'package:hexablock_suite/ui/theme/retro_theme.dart';

import '../fakes/in_memory_auth_repository.dart';

/// Testing API driving [AuthScreen] with an [InMemoryAuthRepository]-backed [AuthController].
final class AuthScreenTestApi {
  AuthScreenTestApi(this._tester);

  final WidgetTester _tester;
  final InMemoryAuthRepository _repository = InMemoryAuthRepository();
  late AuthController _controller;
  StarsTally? _stars;

  // --- GIVEN ---

  Future<AuthScreenTestApi> givenGuestAuthScreen({
    AuthFailure? nextLoginFailure,
    AuthFailure? nextRegisterFailure,
    AuthSessionDto? nextSuccessSession,
  }) async {
    if (nextRegisterFailure != null) {
      _repository.stubRegisterFailure(nextRegisterFailure);
    }
    if (nextLoginFailure != null) {
      _repository.stubLoginFailure(nextLoginFailure);
    }
    if (nextSuccessSession != null) {
      _repository.stubSuccessSession(nextSuccessSession);
    }
    _controller = _buildController();
    await _pumpScreen();
    return this;
  }

  Future<AuthScreenTestApi> givenSignedInAuthScreen(
    AuthSessionDto session, {
    StarsTally? stars,
  }) async {
    _stars = stars;
    _controller = _buildController(initialSession: session);
    await _pumpScreen();
    return this;
  }

  // --- WHEN ---

  Future<AuthScreenTestApi> whenScreenIsDisplayed() async {
    await _tester.pumpAndSettle();
    return this;
  }

  Future<AuthScreenTestApi> whenRegisterTabIsSelected() async {
    await _tester.tap(find.byKey(const ValueKey('auth-mode-register')));
    await _tester.pumpAndSettle();
    return this;
  }

  Future<AuthScreenTestApi> whenCredentialsAreSubmitted({
    required String username,
    required String password,
  }) async {
    await _tester.enterText(
      find.byKey(const ValueKey('auth-username-field')),
      username,
    );
    await _tester.enterText(
      find.byKey(const ValueKey('auth-password-field')),
      password,
    );
    await _tester.tap(find.byKey(const ValueKey('auth-submit-button')));
    await _tester.pumpAndSettle();
    return this;
  }

  Future<AuthScreenTestApi> whenSignOutIsTapped() async {
    await _tester.tap(find.byKey(const ValueKey('auth-logout-button')));
    await _tester.pumpAndSettle();
    return this;
  }

  // --- THEN ---

  void thenSignInFormIsVisible() {
    expect(find.byKey(const ValueKey('auth-username-field')), findsOneWidget);
    expect(find.byKey(const ValueKey('auth-password-field')), findsOneWidget);
    expect(find.byKey(const ValueKey('auth-submit-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('auth-guest-button')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('auth-submit-button')),
        matching: find.text('SIGN IN'),
      ),
      findsOneWidget,
    );
  }

  void thenRegisterActionIsVisible() {
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('auth-submit-button')),
        matching: find.text('CREATE ACCOUNT'),
      ),
      findsOneWidget,
    );
  }

  void thenErrorBannerDisplays(String expectedText) {
    final banner = find.byKey(const ValueKey('auth-error-banner'));
    expect(banner, findsOneWidget);
    expect(
      find.descendant(of: banner, matching: find.text(expectedText)),
      findsOneWidget,
    );
  }

  void thenAuthenticatedStateIsShown({
    required String expectedUsername,
    required String expectedRole,
  }) {
    expect(
      find.byKey(const ValueKey('auth-connected-username')),
      findsOneWidget,
    );
    expect(find.text(expectedUsername), findsOneWidget);
    expect(_textOf(const ValueKey('auth-connected-role')), expectedRole);
    expect(find.byKey(const ValueKey('auth-avatar')), findsOneWidget);
    expect(find.byKey(const ValueKey('auth-connected-badge')), findsOneWidget);
    expect(find.byKey(const ValueKey('auth-logout-button')), findsOneWidget);
  }

  void thenStarsAreShown(String expectedText) {
    expect(_textOf(const ValueKey('auth-stats-stars')), expectedText);
  }

  void thenStarsAreHidden() {
    expect(find.byKey(const ValueKey('auth-stats-stars')), findsNothing);
  }

  String? _textOf(Key key) => _tester.widget<Text>(find.byKey(key)).data;

  void dispose() {
    _controller.dispose();
  }

  AuthController _buildController({AuthSessionDto? initialSession}) =>
      AuthController(
        register: RegisterUseCase(_repository),
        login: LoginUseCase(_repository),
        logout: LogoutUseCase(_repository),
        restoreSession: RestoreSessionUseCase(_repository),
        initialSession: initialSession,
      );

  Future<void> _pumpScreen() async {
    await _tester.pumpWidget(
      MaterialApp(
        theme: RetroTheme.build(),
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: AuthScreen(
          controller: _controller,
          starsTally: () async => _stars,
        ),
      ),
    );
    await _tester.pumpAndSettle();
  }
}
