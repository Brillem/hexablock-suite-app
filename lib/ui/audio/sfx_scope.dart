import 'package:flutter/widgets.dart';

import 'background_music.dart';
import 'sfx.dart';

/// Owns the app-wide [SfxService] and exposes it to the tree.
class SfxScope extends StatefulWidget {
  const SfxScope({super.key, required this.child});

  final Widget child;

  /// The service in scope, or a shared silent-on-failure fallback when none
  /// is installed (e.g. in widget tests).
  static SfxService of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SfxInherited>()?.service ??
      _fallback;

  static final SfxService _fallback = SfxService();

  @override
  State<SfxScope> createState() => _SfxScopeState();
}

class _SfxScopeState extends State<SfxScope> with WidgetsBindingObserver {
  final SfxService _service = SfxService();
  late final BackgroundMusic _music = BackgroundMusic(
    AssetLoopingTrack(),
    _service.muted,
  );

  @override
  void initState() {
    super.initState();
    _service.preload();
    WidgetsBinding.instance.addObserver(this);
    _music.start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _music.setForeground(true);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _music.setForeground(false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _music.dispose();
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _SfxInherited(service: _service, child: widget.child);
}

class _SfxInherited extends InheritedWidget {
  const _SfxInherited({required this.service, required super.child});

  final SfxService service;

  @override
  bool updateShouldNotify(_SfxInherited oldWidget) =>
      service != oldWidget.service;
}
