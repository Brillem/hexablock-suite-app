import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/l10n/app_localizations.dart';
import 'package:hexablock_suite/ui/theme/retro_theme.dart';
import 'package:hexablock_suite/ui/tutorial/tutorial_controller.dart';
import 'package:hexablock_suite/ui/tutorial/tutorial_overlay.dart';
import 'package:hexablock_suite/ui/tutorial/tutorial_store.dart';

/// Testing API for tutorials: when they show, how they end, and what the
/// overlay draws.
final class TutorialTestApi {
  TutorialTestApi(this._tester);

  final WidgetTester? _tester;
  final InMemoryTutorialSeenStore store = InMemoryTutorialSeenStore();
  TutorialController? _controller;
  int _skips = 0;

  TutorialController get controller => _controller!;

  // --- GIVEN ---

  /// A game with tutorial [id] that has started with [moves] moves made.
  Future<TutorialTestApi> givenGameStarted(String? id, {int moves = 0}) async {
    _controller = TutorialController(store);
    await controller.start(id, moves: moves);
    return this;
  }

  Future<TutorialTestApi> givenAlreadySeen(String id) async {
    await store.markSeen(id);
    return this;
  }

  /// The overlay over a 400×800 screen, its hand going [from] → [to].
  Future<TutorialTestApi> givenOverlay({
    required Offset from,
    required Offset to,
    String cue = 'DRAG',
    List<Offset> ghosts = const [],
  }) async {
    await _tester!.pumpWidget(
      MaterialApp(
        theme: RetroTheme.build(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 800,
            child: TutorialOverlay(
              cue: cue,
              locate: () => TutorialPoints(
                from: from,
                to: to,
                ghosts: ghosts,
                radius: 20,
              ),
              onSkip: () => _skips++,
            ),
          ),
        ),
      ),
    );
    await _tester.pump();
    await _tester.pump(const Duration(milliseconds: 100));
    return this;
  }

  // --- WHEN ---

  /// A move brings the count to [moves]; [completed] is whether it did
  /// the tutorial's target event.
  Future<TutorialTestApi> whenMovesBecome(
    int moves, {
    bool completed = true,
  }) async {
    controller.onMoves(moves, completed: completed);
    return this;
  }

  Future<TutorialTestApi> whenSkipped() async {
    await controller.dismiss();
    return this;
  }

  Future<TutorialTestApi> whenReplayed({required int moves}) async {
    controller.replay(moves: moves);
    return this;
  }

  Future<TutorialTestApi> whenSkipTapped() async {
    await _tester!.tap(find.byKey(const ValueKey('tutorial-skip')));
    await _tester.pump();
    return this;
  }

  /// Lets [fraction] of one 2.4 s hand loop pass.
  Future<TutorialTestApi> whenLoopReaches(double fraction) async {
    await _tester!.pump(Duration(milliseconds: (2400 * fraction).round()));
    return this;
  }

  // --- THEN ---

  void thenIsVisible(bool visible) =>
      expect(controller.visible, visible, reason: 'tutorial visible');

  Future<void> thenIsMarkedSeen(String id, bool seen) async =>
      expect(await store.hasSeen(id), seen, reason: '$id seen');

  void thenCanReplay(bool canReplay) =>
      expect(controller.canReplay, canReplay, reason: 'can replay');

  void thenShowsText(String text) =>
      expect(find.text(text), findsOneWidget, reason: 'expected "$text"');

  void thenSkipCount(int count) => expect(_skips, count);

  /// The hand's top-left corner is near [point] (its tip touches it).
  void thenHandIsNear(Offset point) {
    final hand = _tester!.getTopLeft(
      find.byKey(const ValueKey('tutorial-hand')),
    );
    final tip = hand + TutorialOverlay.handTip;
    expect((tip - point).distance, lessThan(2), reason: 'hand tip at $tip');
  }

  /// The hand's tip is within [distance] of [point].
  void thenHandIsWithin(Offset point, double distance) {
    final hand = _tester!.getTopLeft(
      find.byKey(const ValueKey('tutorial-hand')),
    );
    final tip = hand + TutorialOverlay.handTip;
    expect((tip - point).distance, lessThanOrEqualTo(distance));
  }

  void thenTouchesPassThrough() {
    final ignore = _tester!.widget<IgnorePointer>(
      find.byKey(const ValueKey('tutorial-guide')),
    );
    expect(ignore.ignoring, isTrue);
  }

  void dispose() => _controller?.dispose();
}
