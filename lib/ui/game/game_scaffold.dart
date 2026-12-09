import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/game/game_outcome.dart';
import '../../l10n/app_localizations.dart';
import '../audio/game_sounds.dart';
import '../audio/sfx.dart';
import '../audio/sfx_scope.dart';
import '../theme/retro_palette.dart';
import '../widgets/chip_counter.dart';
import '../widgets/felt_background.dart';
import '../widgets/pixel_panel.dart';
import '../widgets/pixel_icon.dart';
import 'game_controller.dart';

/// One value shown in the stats strip above the board.
typedef GameStat = ({String label, String value, IconData icon});

/// An extra action offered in the end-of-game dialog, e.g. "Next level".
typedef EndAction = ({String label, void Function(BuildContext) onPressed});

/// The frame shared by every variant: app bar, stats, board, bottom panel
/// and the victory / defeat dialogs.
class GameScaffold extends StatefulWidget {
  const GameScaffold({
    super.key,
    required this.title,
    required this.controller,
    required this.stats,
    required this.board,
    this.bottom,
    this.showUndo = false,
    this.showRedo = false,
    this.victoryMessage,
    this.defeatMessage,
    this.nextAction,
    this.animating,
    this.victoryStars,
  });

  final String title;
  final GameController controller;
  final List<GameStat> Function(GameSnapshotDto snapshot) stats;
  final Widget Function(GameSnapshotDto snapshot) board;
  final Widget Function(GameSnapshotDto snapshot)? bottom;
  final bool showUndo;
  final bool showRedo;
  final String? victoryMessage;
  final String? defeatMessage;
  final EndAction? nextAction;

  /// True while the board plays a move; the end dialog waits for it.
  final ValueListenable<bool>? animating;

  /// The best stars of this level, read when the victory dialog opens.
  final Future<int?> Function()? victoryStars;

  @override
  State<GameScaffold> createState() => _GameScaffoldState();
}

class _GameScaffoldState extends State<GameScaffold> {
  GameOutcome _lastOutcome = GameOutcome.playing;
  GameSounds? _sounds;
  SfxService? _sfx;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sfx = SfxScope.of(context);
    _sounds = GameSounds(_sfx!);
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChange);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChange);
    _stopWaiting();
    super.dispose();
  }

  void _onChange() {
    _sounds?.onChange(widget.controller);
    final outcome = widget.controller.snapshot?.outcome ?? GameOutcome.playing;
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

  Future<void> _showEnd(GameOutcome outcome) async {
    final snapshot = widget.controller.snapshot!;
    final won = outcome == GameOutcome.victory;
    final next = widget.nextAction;
    final stars = won ? await widget.victoryStars?.call() : null;
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final message = won
        ? widget.victoryMessage ?? l10n.victoryYouWon
        : widget.defeatMessage ?? l10n.defeatNoMoves;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: _EndBanner(won: won),
        content: _EndSummary(
          message: message,
          score: snapshot.score,
          moves: snapshot.moves,
          stars: stars,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).maybePop();
            },
            child: Text(l10n.actionBack),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              widget.controller.start();
            },
            child: Text(l10n.actionPlayAgain),
          ),
          if (won && next != null)
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                next.onPressed(context);
              },
              child: Text(next.label),
            ),
        ],
      ),
    );
  }

  /// Asks before throwing away a game in progress; a fresh or finished game
  /// restarts at once.
  Future<void> _restart(GameSnapshotDto snapshot) async {
    final inProgress =
        snapshot.moves > 0 && snapshot.outcome == GameOutcome.playing;
    if (inProgress) {
      final l10n = AppLocalizations.of(context);
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.restartTitle),
          content: Text(l10n.restartMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.actionRestart),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    widget.controller.start();
  }

  Future<void> _undo() async {
    final error = await widget.controller.undo();
    if (mounted) _reportError(error);
  }

  Future<void> _redo() async {
    final error = await widget.controller.redo();
    if (mounted) _reportError(error);
  }

  void _reportError(String? error) => showMoveError(context, error);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final snapshot = controller.snapshot;
        final l10n = AppLocalizations.of(context);
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.title),
            actions: [
              if (widget.showUndo)
                IconButton(
                  tooltip: l10n.tooltipUndo,
                  icon: const PixelIcon(Icons.undo_rounded),
                  onPressed: snapshot != null && snapshot.canUndo
                      ? _undo
                      : null,
                ),
              if (widget.showRedo)
                IconButton(
                  tooltip: l10n.tooltipRedo,
                  icon: const PixelIcon(Icons.redo_rounded),
                  onPressed: snapshot != null && snapshot.canRedo
                      ? _redo
                      : null,
                ),
              ValueListenableBuilder<bool>(
                valueListenable: _sfx!.muted,
                builder: (context, muted, _) => IconButton(
                  tooltip: muted ? l10n.tooltipUnmute : l10n.tooltipMute,
                  icon: PixelIcon(
                    muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                  ),
                  onPressed: _sfx!.toggleMute,
                ),
              ),
              IconButton(
                tooltip: l10n.actionRestart,
                icon: const PixelIcon(Icons.refresh_rounded),
                onPressed: snapshot == null ? null : () => _restart(snapshot),
              ),
            ],
          ),
          body: FeltBackground(
            child: SafeArea(child: _body(context, snapshot)),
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
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Row(
            children: [
              for (final stat in widget.stats(snapshot))
                Expanded(child: _StatTile(stat: stat)),
            ],
          ),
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

/// The big "WIN" (gold) or "BUST" (red) banner of the end dialog.
class _EndBanner extends StatelessWidget {
  const _EndBanner({required this.won});

  final bool won;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: won ? RetroPalette.gold : RetroPalette.red,
        border: Border.all(
          color: RetroPalette.outline,
          width: RetroPalette.outlineWidth,
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          won
              ? AppLocalizations.of(context).bannerWin
              : AppLocalizations.of(context).bannerBust,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            color: won ? RetroPalette.outline : RetroPalette.cream,
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.stat});

  final GameStat stat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle = theme.textTheme.titleMedium?.copyWith(
      color: RetroPalette.gold,
    );
    final number = int.tryParse(stat.value);
    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 8, bottom: 4),
      child: PixelPanel(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PixelIcon(stat.icon, size: 12, color: RetroPalette.blue),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    stat.label,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            FittedBox(
              child: number == null
                  ? Text(stat.value, style: valueStyle)
                  : ChipCounter(value: number, style: valueStyle),
            ),
          ],
        ),
      ),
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

/// The end dialog body: the message, then the final score as its headline.
class _EndSummary extends StatelessWidget {
  const _EndSummary({
    required this.message,
    required this.score,
    required this.moves,
    this.stars,
  });

  final String message;
  final int score;
  final int moves;
  final int? stars;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        Text(l10n.summaryScore, style: theme.textTheme.labelSmall),
        const SizedBox(height: 8),
        ChipCounter(
          value: score,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: RetroPalette.gold,
          ),
        ),
        const SizedBox(height: 12),
        Text(l10n.summaryMoves(moves), style: theme.textTheme.labelSmall),
        if (stars case final stars?) ...[
          const SizedBox(height: 16),
          Text(l10n.summaryBest, style: theme.textTheme.labelSmall),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                PixelIcon(
                  i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 28,
                  color: RetroPalette.gold,
                ),
            ],
          ),
        ],
      ],
    );
  }
}
