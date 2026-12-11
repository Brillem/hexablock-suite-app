import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../infrastructure/hexa_suite_composition.dart';
import '../l10n/app_localizations.dart';
import 'audio/sfx_scope.dart';
import 'auth/auth_controller.dart';
import 'auth/auth_scope.dart';
import 'locale_scope.dart';
import 'navigation/app_route_observer.dart';
import 'screens/home_screen.dart';
import 'suite_scope.dart';
import 'tutorial/suite_tutorial_store.dart';
import 'tutorial/tutorial_store.dart';
import 'theme/retro_theme.dart';
import 'widgets/crt_overlay.dart';

/// The root widget: theme, locale, the use cases scope and the home screen.
class HexaSuiteApp extends StatefulWidget {
  const HexaSuiteApp({super.key, required this.suite});

  final HexaSuiteComposition suite;

  @override
  State<HexaSuiteApp> createState() => _HexaSuiteAppState();
}

class _HexaSuiteAppState extends State<HexaSuiteApp> {
  /// The chosen language; null follows the device.
  final _locale = ValueNotifier<Locale?>(null);
  late final AuthController _authController;

  @override
  void initState() {
    super.initState();
    _authController = AuthController(
      register: widget.suite.register,
      login: widget.suite.login,
      logout: widget.suite.logout,
      restoreSession: widget.suite.restoreSession,
      syncProgress: widget.suite.syncProgress,
    );
    _authController.restoreSession();
  }

  @override
  void dispose() {
    _authController.dispose();
    _locale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SfxScope(
      child: SuiteScope(
        suite: widget.suite,
        child: TutorialScope(
          store: SuiteTutorialStore(widget.suite),
          child: AuthScope(
            controller: _authController,
            child: LocaleScope(
              locale: _locale,
              child: ValueListenableBuilder<Locale?>(
                valueListenable: _locale,
                builder: (context, locale, _) => MaterialApp(
                  onGenerateTitle: (context) =>
                      AppLocalizations.of(context).appTitle,
                  debugShowCheckedModeBanner: false,
                  theme: RetroTheme.build(),
                  locale: locale,
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  builder: (context, child) => CrtOverlay(child: child!),
                  navigatorObservers: [appRouteObserver],
                  home: const HomeScreen(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
