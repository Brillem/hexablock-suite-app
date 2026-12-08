import 'package:flutter/material.dart';

import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/game/game_outcome.dart';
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
    this.victoryMessage = 'You won!',
    this.defeatMessage = 'No more moves.',
    this.nextAction,
  });

  final String title;
  final GameController controller;
  final List<GameStat> Function(GameSnapshotDto snapshot) stats;
  final Widget Function(GameSnapshotDto snapshot) board;
  final Widget Function(GameSnapshotDto snapshot)? bottom;
  final bool showUndo;
  final bool showRedo;
  final String victoryMessage;
  final String defeatMessage;
  final EndAction? nextAction;

  @override
  State<GameScaffold> createState() => _GameScaffoldState();
}

class _GameScaffoldState extends State<GameScaffold> {
  GameOutcome _lastOutcome = GameOutcome.playing;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChange);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    final outcome = widget.controller.snapshot?.outcome ?? GameOutcome.playing;
    if (outcome != _lastOutcome && outcome != GameOutcome.playing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showEnd(outcome);
      });
    }
    _lastOutcome = outcome;
  }

  Future<void> _showEnd(GameOutcome outcome) async {
    final snapshot = widget.controller.snapshot!;
    final won = outcome == GameOutcome.victory;
    final next = widget.nextAction;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          won ? Icons.emoji_events_rounded : Icons.sentiment_dissatisfied,
          size: 40,
        ),
        title: Text(won ? 'Victory' : 'Game over'),
        content: Text(
          '${won ? widget.victoryMessage : widget.defeatMessage}\n'
          'Score ${snapshot.score} · ${snapshot.moves} moves',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).maybePop();
            },
            child: const Text('Back'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              widget.controller.start();
            },
            child: const Text('Play again'),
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
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Restart?'),
          content: const Text(
            'Your current progress in this game will be lost.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Restart'),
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
    if (mounted) showMoveError(context, error);
  }

  Future<void> _redo() async {
    final error = await widget.controller.redo();
    if (mounted) showMoveError(context, error);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final snapshot = controller.snapshot;
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.title),
            actions: [
              if (widget.showUndo)
                IconButton(
                  tooltip: 'Undo',
                  icon: const Icon(Icons.undo_rounded),
                  onPressed: snapshot != null && snapshot.canUndo
                      ? _undo
                      : null,
                ),
              if (widget.showRedo)
                IconButton(
                  tooltip: 'Redo',
                  icon: const Icon(Icons.redo_rounded),
                  onPressed: snapshot != null && snapshot.canRedo
                      ? _redo
                      : null,
                ),
              IconButton(
                tooltip: 'Restart',
                icon: const Icon(Icons.refresh_rounded),
                onPressed: snapshot == null ? null : () => _restart(snapshot),
              ),
            ],
          ),
          body: SafeArea(child: _body(context, snapshot)),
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
          child: Text('Could not start the game.\n$error'),
        ),
      );
    }
    if (snapshot == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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

class _StatTile extends StatelessWidget {
  const _StatTile({required this.stat});

  final GameStat stat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHigh,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(stat.icon, size: 14, color: theme.colorScheme.primary),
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
            const SizedBox(height: 2),
            FittedBox(
              child: Text(
                stat.value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A bottom panel with a rounded top, used for trays and controls.
class GamePanel extends StatelessWidget {
  const GamePanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: child,
    );
  }
}

/// Shows a rejected move briefly and keeps the board.
void showMoveError(BuildContext context, String? message) {
  if (message == null) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1600),
      ),
    );
}
