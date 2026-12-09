import 'package:flutter/widgets.dart';

/// Hands the selected app [Locale] down the tree; `null` follows the device.
class LocaleScope extends InheritedNotifier<ValueNotifier<Locale?>> {
  const LocaleScope({
    super.key,
    required ValueNotifier<Locale?> locale,
    required super.child,
  }) : super(notifier: locale);

  static ValueNotifier<Locale?> of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LocaleScope>();
    assert(scope != null, 'No LocaleScope above this context');
    return scope!.notifier!;
  }
}
