import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../application/dtos/cell_dtos.dart';
import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/event_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/game/hexa_modes.dart';
import '../../l10n/app_localizations.dart';
import '../board/cell_visual.dart';
import '../board/hex_board.dart';
import '../board/hex_layout.dart';
import '../game/game_controller.dart';
import '../game/game_dialogs.dart';
import '../game/goal_reached_panel.dart';
import '../game/merge_goal_stat.dart';
import '../tutorial/tutorial_overlay.dart';
import '../tutorial/tutorial_targets.dart';
import '../game/game_hud.dart';
import '../game/game_records.dart';
import '../game/game_scaffold.dart';
import '../suite_scope.dart';

/// Hexa Merge: swipe a tile to slide it until it merges or stops.
///
/// Reaching the goal tile shows a notice once; the run goes on until no
/// tile can move.
class MergeScreen extends StatefulWidget {
  const MergeScreen({super.key, this.targetValue});

  /// The goal tile; null keeps the game's default goal.
  final int? targetValue;

  @override
  State<MergeScreen> createState() => _MergeScreenState();
}

class _MergeScreenState extends State<MergeScreen>
    with SingleTickerProviderStateMixin {
  /// Slide time: a base for the first cell, more per extra cell, capped.
  static const firstCell = Duration(milliseconds: 100);
  static const perExtraCell = Duration(milliseconds: 40);
  static const maxSlide = Duration(milliseconds: 240);

  /// The landing bounce after the slide.
  static const landing = Duration(milliseconds: 220);

  late final _motion = AnimationController(vsync: this)
    ..addListener(() => setState(() {}));
  GameController? _controller;
  final _boardKey = GlobalKey();
  GameRecord? _record;

  /// The board shown while a tile slides; null shows the snapshot.
  Map<String, CellValueDto<Object>>? _shown;
  TileSlidDto? _slide;
  bool _merged = false;

  /// Cells that bounce after the slide: the destination and the new tile.
  Set<String> _landed = const {};

  /// The newly spawned tile, which grows from nothing.
  String? _spawned;
  int _playback = 0;

  /// True while a slide plays, so the end dialog waits for it.
  final _animating = ValueNotifier<bool>(false);

  /// Whether a move is being applied, so a second swipe waits its turn.
  bool _moving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final suite = SuiteScope.of(context);
    _record ??= ScoreRecord(suite, HexaModes.hexaMerge);
    _controller ??= GameController(suite, (suite) {
      final seed = math.Random().nextInt(1 << 31);
      final goal = widget.targetValue;
      return suite.startRun.execute(
        StartRunCommand<Object>(
          mode: HexaModes.hexaMerge,
          options: goal == null
              ? MergeOptionsDto(seed: seed)
              : MergeOptionsDto(seed: seed, targetValue: goal),
        ),
      );
    }, resumes: HexaModes.hexaMerge)..start();
  }

  @override
  void dispose() {
    _controller?.dispose();
    _motion.dispose();
    _animating.dispose();
    super.dispose();
  }

  Future<void> _slideTile(
    GameSnapshotDto before,
    String origin,
    String direction,
  ) async {
    // One move at a time: a second swipe while the first is still being
    // applied or animated would replay from an outdated board.
    if (_moving || _shown != null) return;
    _moving = true;
    final String? error;
    try {
      error = await _controller!.move(
        SlideTileDto(origin: origin, direction: direction),
      );
    } finally {
      _moving = false;
    }
    if (!mounted) return;
    showMoveError(context, error);
    if (error != null) return;
    final events = _controller!.lastEvents;
    final slide = events.whereType<TileSlidDto>().firstOrNull;
    if (slide == null) return;
    await _play(before, slide, merged: events.any((e) => e is TilesMergedDto));
    final goal = events.whereType<GoalReachedDto>().firstOrNull;
    if (goal != null && mounted) await _announceGoal(goal.value);
  }

  /// Shows the goal notice once the merge that reached it has played.
  Future<void> _announceGoal(int value) => showGameDialog<void>(
    context,
    builder: (dialogContext) => GoalReachedPanel(
      value: value,
      onKeepPlaying: () => Navigator.of(dialogContext).pop(),
    ),
  );

  /// Slides the tile across the old board, then bounces where it landed.
  Future<void> _play(
    GameSnapshotDto before,
    TileSlidDto slide, {
    required bool merged,
  }) async {
    final playback = ++_playback;
    _animating.value = true;
    try {
      await _animate(before, slide, merged: merged, playback: playback);
    } finally {
      if (mounted && playback == _playback) _animating.value = false;
    }
  }

  Future<void> _animate(
    GameSnapshotDto before,
    TileSlidDto slide, {
    required bool merged,
    required int playback,
  }) async {
    final after = _controller!.snapshot!.board.filledCells;
    final cells = HexLayout.distance(slide.from, slide.to);
    final travel = firstCell + perExtraCell * (cells - 1);
    setState(() {
      _shown = {...before.board.filledCells}..remove(slide.from);
      _slide = slide;
      _merged = merged;
      _landed = const {};
      _spawned = null;
    });
    _motion.duration = travel < maxSlide ? travel : maxSlide;
    await _motion.forward(from: 0).orCancel.catchError((_) {});
    if (!mounted || playback != _playback) return;
    final spawned = after.keys
        .where((k) => k != slide.to && !before.board.filledCells.containsKey(k))
        .firstOrNull;
    setState(() {
      _shown = null;
      _slide = null;
      _landed = {slide.to};
      _spawned = spawned;
    });
    _motion.duration = landing;
    await _motion.forward(from: 0).orCancel.catchError((_) {});
    if (!mounted || playback != _playback) return;
    setState(() {
      _landed = const {};
      _spawned = null;
    });
  }

  /// Landing bounce: a merge swells, a plain slide settles, a spawn grows.
  Map<String, double> get _pop {
    if (_slide != null || !_motion.isAnimating) return const {};
    final t = _motion.value;
    final bump = math.sin(math.pi * t);
    return {
      for (final key in _landed) key: 1 + bump * (_merged ? 0.22 : 0.08),
      ?_spawned: Curves.easeOutBack.transform(t),
    };
  }

  /// The highest tile on the board.
  static int _bestTile(GameSnapshotDto snapshot) {
    var best = 0;
    for (final cell in snapshot.board.filledCells.values) {
      if (cell.details case NumericCellDetailsDto(:final value)) {
        if (value > best) best = value;
      }
    }
    return best;
  }

  /// Moves left until the next tile spawns: one spawns after every
  /// [MergeStateDetailsDto.spawnEvery] moves.
  static int _movesToSpawn(GameSnapshotDto snapshot) {
    final every = switch (snapshot.variant.details) {
      MergeStateDetailsDto(:final spawnEvery) => spawnEvery,
      _ => 1,
    };
    return every - snapshot.moves % every;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GameScaffold(
      animating: _animating,
      title: 'Hexa Merge',
      modeName: 'Hexa Merge',
      accent: ModeAccent.merge,
      controller: _controller!,
      showUndo: true,
      record: _record,
      defeatMessage: l10n.defeatNoTileMoves,
      tutorial: TutorialSpec(
        id: 'merge',
        cue: l10n.tutorialSwipe,
        completes: (events, _) => events.any((e) => e is TilesMergedDto),
        locate: () {
          final snapshot = _controller?.snapshot;
          if (snapshot == null) return null;
          final slide = TutorialTargets.mergeSlide(
            positions: snapshot.board.positions,
            values: {
              for (final entry in snapshot.board.filledCells.entries)
                if (entry.value.details case NumericCellDetailsDto(
                  :final value,
                ))
                  entry.key: value,
            },
          );
          return TutorialTargets.swipe(
            boardKey: _boardKey,
            slide: slide == null ? null : (from: slide.from, to: slide.to),
          );
        },
      ),
      endStats: (snapshot) => [
        GameStat(label: l10n.statBestTile, value: '${_bestTile(snapshot)}'),
      ],
      stats: (snapshot) => [
        GameStat(label: l10n.statScore, value: '${snapshot.score}', gold: true),
        GameStat(label: l10n.statMoves, value: '${snapshot.moves}'),
        if (snapshot.variant.details case final MergeStateDetailsDto details)
          mergeGoalStat(details, bestTile: _bestTile(snapshot), l10n: l10n)
        else
          GameStat(label: l10n.statBestTile, value: '${_bestTile(snapshot)}'),
      ],
      board: (snapshot) {
        final slide = _slide;
        final shown = _shown ?? snapshot.board.filledCells;
        final count = _movesToSpawn(snapshot);
        return Column(
          children: [
            Expanded(
              child: HexBoard(
                key: _boardKey,
                positions: snapshot.board.positions,
                cells: {
                  for (final entry in shown.entries)
                    entry.key: CellPalette.of(entry.value),
                },
                sliding: slide == null
                    ? null
                    : SlidingTile(
                        from: slide.from,
                        to: slide.to,
                        visual: CellVisual(
                          fill: CellPalette.merge(slide.value),
                          label: '${slide.value}',
                        ),
                        t: _motion.value,
                      ),
                pop: _pop,
                onSwipeCell: (origin, direction) {
                  if (snapshot.board.filledCells.containsKey(origin)) {
                    _slideTile(snapshot, origin, direction);
                  }
                },
              ),
            ),
            const SizedBox(height: 16),
            InfoChip(
              key: const ValueKey('merge-next-tile'),
              text: l10n.mergeNextTile(count),
              color: CellPalette.merge(2),
            ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}
