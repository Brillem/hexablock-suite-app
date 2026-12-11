import 'package:flutter/foundation.dart';

import 'tutorial_store.dart';

/// Decides when a game's tutorial is on screen: on the first play of its
/// mode, and again when replayed from the pause menu. It ends with the
/// first move that does its target event (a cleared line, a merge, a won
/// level) or SKIP, and is then remembered as seen.
class TutorialController extends ChangeNotifier {
  TutorialController(this._store);

  final TutorialSeenStore _store;
  String? _id;
  bool _visible = false;

  /// The move count when the tutorial appeared; a higher one ends it.
  int _shownAtMoves = 0;

  /// Whether the tutorial is on screen.
  bool get visible => _visible;

  /// Whether this game has a tutorial the pause menu can replay.
  bool get canReplay => _id != null;

  /// Starts tutorial [id] (null: none) for a game with [moves] moves made;
  /// it shows only if it was never seen.
  Future<void> start(String? id, {int moves = 0}) async {
    _id = id;
    _visible = false;
    if (id != null && !await _store.hasSeen(id)) _show(moves);
    notifyListeners();
  }

  /// Shows the tutorial again until its target event.
  void replay({required int moves}) {
    if (_id == null) return;
    _show(moves);
    notifyListeners();
  }

  /// Ends the tutorial when a move made since it appeared [completed] its
  /// target event.
  void onMoves(int moves, {bool completed = true}) {
    if (_visible && completed && moves > _shownAtMoves) dismiss();
  }

  /// Ends the tutorial (SKIP or the expected action) and marks it seen.
  Future<void> dismiss() async {
    final id = _id;
    if (!_visible || id == null) return;
    _visible = false;
    notifyListeners();
    await _store.markSeen(id);
  }

  void _show(int moves) {
    _visible = true;
    _shownAtMoves = moves;
  }
}
