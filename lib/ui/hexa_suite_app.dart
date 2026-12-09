import 'package:flutter/material.dart';

import '../infrastructure/hexa_suite_composition.dart';
import 'audio/sfx_scope.dart';
import 'navigation/app_route_observer.dart';
import 'screens/home_screen.dart';
import 'suite_scope.dart';
import 'theme/retro_theme.dart';
import 'widgets/crt_overlay.dart';

/// The root widget: theme, the use cases scope and the home screen.
class HexaSuiteApp extends StatelessWidget {
  const HexaSuiteApp({super.key, required this.suite});

  final HexaSuiteComposition suite;

  @override
  Widget build(BuildContext context) {
    return SfxScope(
      child: SuiteScope(
        suite: suite,
        child: MaterialApp(
          title: 'HexaBlock Suite',
          debugShowCheckedModeBanner: false,
          theme: RetroTheme.build(),
          builder: (context, child) => CrtOverlay(child: child!),
          navigatorObservers: [appRouteObserver],
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
