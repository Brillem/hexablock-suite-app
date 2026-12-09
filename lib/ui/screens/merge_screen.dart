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
import '../game/game_scaffold.dart';
import '../suite_scope.dart';
import '../widgets/pixel_icon.dart';
import '../theme/retro_palette.dart';

/// Hexa Merge: select one tile, then swipe it or pick a direction.
class MergeScreen extends StatefulWidget {
  const MergeScreen({super.key, this.targetValue = 2048});

  final int targetValue;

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
  String? _selected;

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
    _controller ??= GameController(
      SuiteScope.of(context),
      (suite) => suite.startRun.execute(
        StartRunCommand<Object>(
          mode: HexaModes.hexaMerge,
          options: MergeOptionsDto(
            seed: math.Random().nextInt(1 << 31),
            targetValue: widget.targetValue,
          ),
        ),
      ),
    )..start();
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
    setState(() => _selected = null);
    final events = _controller!.lastEvents;
    final slide = events.whereType<TileSlidDto>().firstOrNull;
    if (slide == null) return;
    await _play(before, slide, merged: events.any((e) => e is TilesMergedDto));
  }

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

  void _tap(GameSnapshotDto snapshot, String key) {
    final filled = snapshot.board.filledCells.containsKey(key);
    setState(() => _selected = filled && key != _selected ? key : null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GameScaffold(
      animating: _animating,
      title: 'Hexa Merge',
      controller: _controller!,
      showUndo: true,
      victoryMessage: l10n.victoryReached(widget.targetValue),
      defeatMessage: l10n.defeatNoTileMoves,
      stats: (snapshot) => [
        (
          label: l10n.statScore,
          value: '${snapshot.score}',
          icon: Icons.star_rounded,
        ),
        (
          label: l10n.statMoves,
          value: '${snapshot.moves}',
          icon: Icons.swipe_rounded,
        ),
        (
          label: l10n.statTarget,
          value: switch (snapshot.variant.details) {
            MergeStateDetailsDto(:final targetValue) => '$targetValue',
            _ => '${widget.targetValue}',
          },
          icon: Icons.flag_rounded,
        ),
      ],
      board: (snapshot) {
        final selected = snapshot.board.filledCells.containsKey(_selected)
            ? _selected
            : null;
        final slide = _slide;
        final shown = _shown ?? snapshot.board.filledCells;
        return HexBoard(
          positions: snapshot.board.positions,
          cells: {
            for (final entry in shown.entries)
              entry.key: CellPalette.of(entry.value),
          },
          highlighted: _shown == null ? {?selected} : const {},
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
          onTapCell: (key) => _tap(snapshot, key),
          onSwipeCell: (origin, direction) {
            if (snapshot.board.filledCells.containsKey(origin)) {
              _slideTile(snapshot, origin, direction);
            }
          },
        );
      },
      bottom: (snapshot) {
        final selected = snapshot.board.filledCells.containsKey(_selected)
            ? _selected
            : null;
        return GamePanel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                selected == null ? l10n.mergeHintSelect : l10n.mergeHintMove,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: RetroPalette.cream, height: 1.7),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              _DirectionPad(
                onDirection: selected == null
                    ? null
                    : (direction) => _slideTile(snapshot, selected, direction),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Six arrow buttons laid out like the hex neighbours of a cell.
class _DirectionPad extends StatelessWidget {
  const _DirectionPad({required this.onDirection});

  final ValueChanged<String>? onDirection;

  Widget _button(String direction) {
    final v = HexLayout.center(direction);
    return IconButton.filled(
      style: IconButton.styleFrom(
        backgroundColor: RetroPalette.blue,
        foregroundColor: RetroPalette.cream,
        disabledBackgroundColor: RetroPalette.panelLight,
        disabledForegroundColor: RetroPalette.muted.withValues(alpha: 0.5),
        side: const BorderSide(
          color: RetroPalette.outline,
          width: RetroPalette.outlineWidth,
        ),
      ),
      key: ValueKey('dir-$direction'),
      onPressed: onDirection == null ? null : () => onDirection!(direction),
      icon: Transform.rotate(
        angle: math.atan2(v.dy, v.dx),
        child: const PixelIcon(Icons.arrow_forward_rounded),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(width: 12);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [_button('0,-1'), gap, _button('1,-1')],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _button('-1,0'),
            const SizedBox(width: 56),
            _button('1,0'),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [_button('-1,1'), gap, _button('0,1')],
        ),
      ],
    );
  }
}
