import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/game/game_outcome.dart';
import '../../l10n/app_localizations.dart';
import '../audio/game_sounds.dart';
import '../audio/sfx.dart';
import '../audio/sfx_scope.dart';
import '../theme/retro_palette.dart';
import '../tutorial/tutorial_controller.dart';
import '../tutorial/tutorial_overlay.dart';
import '../tutorial/tutorial_store.dart';
import '../widgets/felt_background.dart';
import 'game_controller.dart';
import 'game_dialogs.dart';
import 'game_end_panels.dart';
import 'game_hud.dart';
import 'game_records.dart';

export 'game_hud.dart' show GameStat, ModeAccent;

/// An extra action offered in the victory panel, e.g. "Next level".
typedef EndAction = ({String label, void Function(BuildContext) onPressed});

/// The frame shared by every variant: header, stat bar, board, bottom
/// panel, the pause menu and the victory / defeat panels.
class GameScaffold extends StatefulWidget {
  const GameScaffold({
    super.key,
    required this.title,
    required this.modeName,
    required this.accent,
    required this.controller,
    required this.stats,
    required this.board,
    this.bottom,
    this.showUndo = false,
    this.defeatMessage,
    this.caption,
    this.inLevel = false,
    this.nextAction,
    this.animating,
    this.record,
    this.endStats,
    this.onPausedChanged,
    this.tutorial,
  });

  /// The text of the mode pill, e.g. "FIT · LEVEL 6".
  final String title;

  /// The mode's name, shown in the pause menu and as the defeat caption.
  final String modeName;

  /// The mode color on the left edge of the pill.
  final Color accent;
  final GameController controller;
  final List<GameStat> Function(GameSnapshotDto snapshot) stats;
  final Widget Function(GameSnapshotDto snapshot) board;
  final Widget Function(GameSnapshotDto snapshot)? bottom;

  /// Shows UNDO in the header (Merge); Fit has its own action row.
  final bool showUndo;

  /// The one-line reason on the defeat panel.
  final String? defeatMessage;

  /// The line above WIN!; defaults to [modeName].
  final String? caption;

  /// Whether the game is a level, so the end panels go back to LEVELS.
  final bool inLevel;
  final EndAction? nextAction;

  /// True while the board plays a move; the end panel waits for it.
  final ValueListenable<bool>? animating;

  /// The stored best this run is compared against at the end.
  final GameRecord? record;

  /// Extra end-panel stats after MOVES, e.g. Fit's TIME.
  final List<GameStat> Function(GameSnapshotDto snapshot)? endStats;

  /// Told when the pause menu opens (true) and closes (false).
  final ValueChanged<bool>? onPausedChanged;

  /// The game's tutorial, shown on its first play and from the pause menu.
  final TutorialSpec? tutorial;

  @override
  State<GameScaffold> createState() => _GameScaffoldState();
}

class _GameScaffoldState extends State<GameScaffold>
    with WidgetsBindingObserver {
  GameOutcome _lastOutcome = GameOutcome.playing;
  GameSounds? _sounds;
  SfxService? _sfx;

  /// The record read when the current game started.
  Future<void>? _captured;
  bool _hadSnapshot = false;
  TutorialController? _tutorial;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  /// Whether the pause menu is open, so returning to the app keeps the
  /// clock stopped.
  bool _menuOpen = false;

  /// Stops the clock and saves the game when the app leaves the screen, and
  /// restarts the clock when the player comes back to the game. Going to the
  /// background also stores a Merge run's best so far, in case the app is
  /// closed from there.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      widget.controller.setPaused(true);
      widget.controller.checkpoint();
      if (state == AppLifecycleState.paused) {
        widget.controller.saveProgressSoFar();
      }
    } else if (state == AppLifecycleState.resumed && !_menuOpen) {
      widget.controller.setPaused(false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sfx = SfxScope.of(context);
    _sounds = GameSounds(_sfx!);
    if (_tutorial == null) {
      _tutorial = TutorialController(TutorialScope.of(context));
      widget.controller.addListener(_onChange);
      _onChange();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Leaving the screen stores a Merge run's best so far for the home card.
    widget.controller.saveProgressSoFar();
    widget.controller.removeListener(_onChange);
    _tutorial?.dispose();
    _stopWaiting();
    super.dispose();
  }

  void _onChange() {
    _sounds?.onChange(widget.controller);
    final snapshot = widget.controller.snapshot;
    // A new game starts: read the best it will be compared against, and
    // show the tutorial if this mode was never played.
    if (snapshot != null && !_hadSnapshot) {
      _captured = widget.record?.capture();
      _tutorial?.start(widget.tutorial?.id, moves: snapshot.moves);
    }
    if (snapshot != null) {
      final completes = widget.tutorial?.completes;
      _tutorial?.onMoves(
        snapshot.moves,
        completed:
            completes == null ||
            completes(widget.controller.lastEvents, snapshot),
      );
    }
    _hadSnapshot = snapshot != null;
    final outcome = snapshot?.outcome ?? GameOutcome.playing;
    if (outcome != _lastOutcome && outcome != GameOutcome.playing) {
      // Checked after the frame: the screen starts its playback only once the
      // move it awaited returns, which is after this notification.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _whenIdle(() => _showEnd(outcome));
      });
    }
    _lastOutcome = outcome;
  }

  /// Runs [action] once [GameScaffold.animating] is false.
  void _whenIdle(VoidCallback action) {
    final animating = widget.animating;
    if (animating == null || !animating.value) return action();
    _stopWaiting();
    void listener() {
      if (animating.value) return;
      _stopWaiting();
      if (mounted) action();
    }

    animating.addListener(listener);
    _idleListener = listener;
  }

  /// The pending [_whenIdle] listener, removed on dispose.
  VoidCallback? _idleListener;

  void _stopWaiting() {
    final listener = _idleListener;
    if (listener != null) widget.animating?.removeListener(listener);
    _idleListener = null;
  }

  String get _backLabel {
    final l10n = AppLocalizations.of(context);
    return widget.inLevel ? l10n.endLevels : l10n.endHome;
  }

  Future<void> _showEnd(GameOutcome outcome) async {
    final snapshot = widget.controller.snapshot!;
    final won = outcome == GameOutcome.victory;
    final l10n = AppLocalizations.of(context);
    await _captured;
    final record = await widget.record?.judge(snapshot, l10n);
    if (!mounted) return;
    final stats = [
      GameStat(label: l10n.statMoves, value: '${snapshot.moves}'),
      ...?widget.endStats?.call(snapshot),
      ?record?.previousBest,
    ];
    final next = widget.nextAction;
    final newBest = record?.newBest ?? false;
    await showGameDialog<void>(
      context,
      builder: (dialogContext) {
        void close() => Navigator.of(dialogContext).pop();
        void replay() {
          close();
          widget.controller.start(fresh: true);
        }

        void back() {
          close();
          _leave();
        }

        return won
            ? WinPanel(
                caption: widget.caption ?? widget.modeName,
                score: snapshot.score,
                newBest: newBest,
                stars: record?.stars,
                stats: stats,
                backLabel: _backLabel,
                onNext: next == null
                    ? null
                    : () {
                        close();
                        next.onPressed(context);
                      },
                onReplay: replay,
                onBack: back,
              )
            : DefeatPanel(
                caption: widget.modeName,
                reason: widget.defeatMessage ?? l10n.defeatNoMoves,
                score: snapshot.score,
                newBest: newBest,
                stats: stats,
                backLabel: _backLabel,
                onPlayAgain: replay,
                onBack: back,
              );
      },
    );
  }

  /// Leaves the game screen after storing a Merge run's best so far, so the
  /// home screen reloads it when it comes back into view.
  Future<void> _leave() async {
    await widget.controller.saveProgressSoFar();
    if (mounted) Navigator.of(context).maybePop();
  }

  /// Opens the pause menu; RESTART asks first while a run is in progress,
  /// and CANCEL there goes back to the menu.
  Future<void> _pause() async {
    widget.onPausedChanged?.call(true);
    _menuOpen = true;
    widget.controller.setPaused(true);
    widget.controller.checkpoint();
    try {
      while (true) {
        if (!mounted) return;
        final choice = await showGameDialog<PauseChoice>(
          context,
          dismissible: true,
          builder: (dialogContext) => PauseMenu(
            modeName: widget.modeName,
            score: widget.controller.snapshot?.score ?? 0,
            muted: _sfx!.muted,
            onToggleSound: _sfx!.toggleMute,
            hasTutorial: _tutorial?.canReplay ?? false,
            onChoice: (choice) => Navigator.of(dialogContext).pop(choice),
          ),
        );
        if (!mounted) return;
        switch (choice) {
          case null || PauseChoice.resume:
            return;
          case PauseChoice.quit:
            _leave();
            return;
          case PauseChoice.tutorial:
            _tutorial?.replay(moves: widget.controller.snapshot?.moves ?? 0);
            return;
          case PauseChoice.restart:
            if (await _confirmRestart()) {
              widget.controller.start(fresh: true);
              return;
            }
        }
      }
    } finally {
      _menuOpen = false;
      widget.controller.setPaused(false);
      if (mounted) widget.onPausedChanged?.call(false);
    }
  }

  /// Whether to restart: a fresh or finished game restarts at once.
  Future<bool> _confirmRestart() async {
    final snapshot = widget.controller.snapshot;
    if (snapshot == null) return false;
    final inProgress =
        snapshot.moves > 0 && snapshot.outcome == GameOutcome.playing;
    if (!inProgress) return true;
    final confirmed = await showGameDialog<bool>(
      context,
      builder: (dialogContext) => RestartConfirm(
        score: snapshot.score,
        onCancel: () => Navigator.of(dialogContext).pop(false),
        onConfirm: () => Navigator.of(dialogContext).pop(true),
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _undo() async {
    final error = await widget.controller.undo();
    if (mounted) showMoveError(context, error);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.controller, _tutorial]),
      builder: (context, _) {
        final snapshot = widget.controller.snapshot;
        final playing =
            snapshot != null && snapshot.outcome == GameOutcome.playing;
        final tutorial = widget.tutorial;
        final showTutorial =
            playing && tutorial != null && (_tutorial?.visible ?? false);
        return Scaffold(
          body: FeltBackground(
            child: SafeArea(
              child: Stack(
                children: [
                  Column(
                    children: [
                      GameHeader(
                        title: widget.title,
                        accent: widget.accent,
                        showUndo: widget.showUndo,
                        onBack: _leave,
                        onUndo: snapshot != null && snapshot.canUndo
                            ? _undo
                            : null,
                        onPause: playing ? _pause : null,
                      ),
                      Expanded(child: _body(context, snapshot)),
                    ],
                  ),
                  if (showTutorial)
                    Positioned.fill(
                      child: TutorialOverlay(
                        key: ValueKey('tutorial-${tutorial.id}'),
                        cue: tutorial.cue,
                        locate: tutorial.locate,
                        onSkip: () => _tutorial?.dismiss(),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, GameSnapshotDto? snapshot) {
    final error = widget.controller.loadError;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(AppLocalizations.of(context).loadGameError('$error')),
        ),
      );
    }
    if (snapshot == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: GameStatBar(stats: widget.stats(snapshot)),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: widget.board(snapshot),
          ),
        ),
        if (widget.bottom != null) widget.bottom!(snapshot),
      ],
    );
  }
}

/// A bottom panel with a flat outlined top, used for trays and controls.
class GamePanel extends StatelessWidget {
  const GamePanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      decoration: const BoxDecoration(
        color: RetroPalette.panel,
        border: Border(
          top: BorderSide(
            color: RetroPalette.outline,
            width: RetroPalette.outlineWidth,
          ),
        ),
      ),
      child: child,
    );
  }
}

/// Shows a rejected move briefly and keeps the board.
void showMoveError(BuildContext context, String? message) {
  if (message == null) return;
  SfxScope.of(context).play(Sfx.error);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: RetroPalette.red,
        duration: const Duration(milliseconds: 1600),
      ),
    );
}
