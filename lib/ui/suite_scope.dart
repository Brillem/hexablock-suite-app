import 'package:flutter/widgets.dart';

import '../infrastructure/hexa_suite_composition.dart';

/// Hands the composition root's use cases down the widget tree.
class SuiteScope extends InheritedWidget {
  const SuiteScope({super.key, required this.suite, required super.child});

  final HexaSuiteComposition suite;

  static HexaSuiteComposition of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SuiteScope>();
    assert(scope != null, 'No SuiteScope above this context');
    return scope!.suite;
  }

  @override
  bool updateShouldNotify(SuiteScope oldWidget) => oldWidget.suite != suite;
}
