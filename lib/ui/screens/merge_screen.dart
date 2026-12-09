import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/game/hexa_modes.dart';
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

class _MergeScreenState extends State<MergeScreen> {
  GameController? _controller;
  String? _selected;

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
    super.dispose();
  }

  Future<void> _slide(String origin, String direction) async {
    final error = await _controller!.move(
      SlideTileDto(origin: origin, direction: direction),
    );
    if (!mounted) return;
    showMoveError(context, error);
    if (error == null) setState(() => _selected = null);
  }

  void _tap(GameSnapshotDto snapshot, String key) {
    final filled = snapshot.board.filledCells.containsKey(key);
    setState(() => _selected = filled && key != _selected ? key : null);
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Hexa Merge',
      controller: _controller!,
      showUndo: true,
      victoryMessage: 'You reached ${widget.targetValue}!',
      defeatMessage: 'No tile can move.',
      stats: (snapshot) => [
        (label: 'Score', value: '${snapshot.score}', icon: Icons.star_rounded),
        (label: 'Moves', value: '${snapshot.moves}', icon: Icons.swipe_rounded),
        (
          label: 'Target',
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
        return HexBoard(
          positions: snapshot.board.positions,
          cells: {
            for (final entry in snapshot.board.filledCells.entries)
              entry.key: CellPalette.of(entry.value),
          },
          highlighted: {?selected},
          onTapCell: (key) => _tap(snapshot, key),
          onSwipeCell: (origin, direction) {
            if (snapshot.board.filledCells.containsKey(origin)) {
              _slide(origin, direction);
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
                selected == null
                    ? 'Tap a tile, then pick a direction - or swipe it.'
                    : 'Move the selected tile',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: RetroPalette.cream, height: 1.7),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              _DirectionPad(
                onDirection: selected == null
                    ? null
                    : (direction) => _slide(selected, direction),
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
