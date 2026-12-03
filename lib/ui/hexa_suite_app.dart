import 'package:flutter/material.dart';

import '../infrastructure/hexa_suite_composition.dart';
import 'screens/home_screen.dart';
import 'suite_scope.dart';

/// The root widget: theme, the use cases scope and the home screen.
class HexaSuiteApp extends StatelessWidget {
  const HexaSuiteApp({super.key, required this.suite});

  final HexaSuiteComposition suite;

  static ThemeData _theme(Brightness brightness) => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF3F51B5),
      brightness: brightness,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SuiteScope(
      suite: suite,
      child: MaterialApp(
        title: 'HexaBlock Suite',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        home: const HomeScreen(),
      ),
    );
  }
}
