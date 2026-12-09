import 'dart:async';

import 'package:flutter/material.dart';

import '../../application/dtos/board_dtos.dart';
import '../../application/dtos/cell_dtos.dart';
import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/game/game_outcome.dart';
import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import '../../l10n/app_localizations.dart';
import '../board/cell_visual.dart';
import '../board/hex_board.dart';
import '../board/hex_layout.dart';
import '../board/piece_preview.dart';
import '../game/game_controller.dart';
import '../game/game_scaffold.dart';
import '../suite_scope.dart';
import '../widgets/pixel_icon.dart';

/// Hexa Fit: rotate pieces and fill the figure. A placed piece is lifted with
/// a tap or dragged straight to another spot.
class FitScreen extends StatefulWidget {
  const FitScreen({super.key, required this.levelId, this.nextAction});

  final LevelID levelId;
  final EndAction? nextAction;

  @override
  State<FitScreen> createState() => _FitScreenState();
}

class _FitScreenState extends State<FitScreen> {
  final _cellScale = ValueNotifier<double>(0);
  GameController? _controller;
  int? _selectedId;
  int _rotation = 0;
  String? _hover;

  /// The placed piece being dragged across the board, if any.
  BoardGrab? _lifted;

  /// The attempt time shown to the player. The score uses the game's own
  /// clock, which starts with the attempt just like this one.
  final _clock = Stopwatch();
  Timer? _ticker;
  bool _restarting = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??=
        GameController(
            SuiteScope.of(context),
            (suite) => suite.startLevel.execute(
              StartLevelCommand(levelId: widget.levelId),
            ),
          )
          ..addListener(_syncClock)
          ..start();
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (_clock.isRunning) setState(() {});
    });
  }

  /// Restarts the clock with each attempt and stops it when the game ends.
  void _syncClock() {
    final snapshot = _controller!.snapshot;
    if (snapshot == null) {
      _restarting = true;
      _clock
        ..stop()
        ..reset();
      return;
    }
    if (_restarting) {
      _restarting = false;
      _clock.start();
    }
    if (snapshot.outcome != GameOutcome.playing) _clock.stop();
  }

  /// The best stars saved for this level, which include this win.
  Future<int?> _bestStars() async {
    final levels = await SuiteScope.of(context).listLevels
        .execute(HexaModes.hexaFit);
    for (final level in levels) {
      if (level.levelId == widget.levelId) return level.stars;
    }
    return null;
  }

  String get _time {
    final seconds = _clock.elapsed.inSeconds;
    final minutes = seconds ~/ 60;
    return '$minutes:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _controller?.dispose();
    _cellScale.dispose();
    super.dispose();
  }

  PieceDto? _selected(GameSnapshotDto snapshot) {
    final pieces = snapshot.visiblePieces;
    if (pieces.isEmpty) return null;
    return pieces.firstWhere(
      (piece) => piece.id == _selectedId,
      orElse: () => pieces.first,
    );
  }

  List<String> _rotated(PieceDto piece) => [
    for (final c in piece.components) HexLayout.rotate(c, _rotation),
  ];

  Future<void> _tap(GameSnapshotDto snapshot, String key) async {
    final placed = snapshot.board.filledCells[key]?.details;
    final Object move;
    if (placed is NumericCellDetailsDto) {
      move = RemoveFitPieceDto(pieceId: placed.value);
    } else {
      final piece = _selected(snapshot);
      if (piece == null) return;
      move = PlaceFitPieceDto(
        pieceId: piece.id,
        anchor: key,
        rotationSteps: _rotation,
      );
    }
    final error = await _controller!.move(move);
    if (!mounted) return;
    showMoveError(context, error);
    if (error == null && move is PlaceFitPieceDto) {
      setState(() {
        _selectedId = null;
        _rotation = 0;
      });
    }
  }

  int? _pieceAt(GameSnapshotDto snapshot, String cell) {
    final details = snapshot.board.filledCells[cell]?.details;
    return details is NumericCellDetailsDto ? details.value : null;
  }

  /// The placed piece under [cell], with its cells relative to that cell.
  BoardGrab? _grabAt(GameSnapshotDto snapshot, String cell) {
    final id = _pieceAt(snapshot, cell);
    if (id == null) return null;
    final visual = CellVisual(fill: CellPalette.piece(id));
    return BoardGrab(
      id: id,
      origin: cell,
      cells: {
        for (final key in snapshot.board.filledCells.keys)
          if (_pieceAt(snapshot, key) == id)
            HexLayout.subtract(key, cell): visual,
      },
    );
  }

  /// Whether the lifted piece would lie on the figure with its held cell on
  /// [target], over empty cells or its own.
  bool _fitsAt(GameSnapshotDto snapshot, BoardGrab grab, String target) {
    final positions = snapshot.board.positions.toSet();
    return grab.cells.keys.every((c) {
      final cell = HexLayout.add(target, c);
      return positions.contains(cell) &&
          (!snapshot.board.filledCells.containsKey(cell) ||
              _pieceAt(snapshot, cell) == grab.id);
    });
  }

  /// Moves a placed piece so its held cell lands on [target], as one move.
  ///
  /// A drop where the piece cannot lie is rejected before anything moves.
  Future<void> _reposition(BoardGrab grab, String target) async {
    if (target == grab.origin) return;
    final snapshot = _controller!.snapshot;
    final error = snapshot == null || !_fitsAt(snapshot, grab, target)
        ? AppLocalizations.of(context).invalidMove
        : await _controller!.move(
            MoveFitPieceDto(
              pieceId: grab.id as int,
              offset: HexLayout.subtract(target, grab.origin),
            ),
          );
    if (!mounted) return;
    showMoveError(context, error);
  }

  void _select(GameSnapshotDto snapshot, int id) {
    setState(() {
      // Compare with the shown selection, which defaults to the first piece.
      if (_selected(snapshot)?.id != id) _rotation = 0;
      _selectedId = id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GameScaffold(
      title: l10n.levelTitle('Hexa Fit', widget.levelId.id),
      controller: _controller!,
      showUndo: true,
      showRedo: true,
      victoryMessage: l10n.victoryFigure,
      nextAction: widget.nextAction,
      victoryStars: _bestStars,
      stats: (snapshot) => [
        (
          label: l10n.statScore,
          value: '${snapshot.score}',
          icon: Icons.star_rounded,
        ),
        (
          label: l10n.statMoves,
          value: '${snapshot.moves}',
          icon: Icons.touch_app,
        ),
        (label: l10n.statTime, value: _time, icon: Icons.timer_rounded),
        (
          label: l10n.statPieces,
          value: '${snapshot.visiblePieces.length}',
          icon: Icons.extension_rounded,
        ),
      ],
      board: (snapshot) {
        final selected = _selected(snapshot);
        final lifted = _lifted;
        final hover = _hover;
        final ghost = <String, Color>{};
        if (lifted != null && hover != null) {
          final fill = CellPalette.piece(lifted.id as int);
          for (final c in lifted.cells.keys) {
            ghost[HexLayout.add(hover, c)] = fill;
          }
        } else if (selected != null &&
            hover != null &&
            !snapshot.board.filledCells.containsKey(hover)) {
          final fill = CellPalette.piece(selected.id);
          for (final c in _rotated(selected)) {
            ghost[HexLayout.add(hover, c)] = fill;
          }
        }
        return HexBoard(
          positions: snapshot.board.positions,
          cells: {
            for (final entry in snapshot.board.filledCells.entries)
              // The dragged piece leaves its cells looking empty.
              if (lifted == null || _pieceAt(snapshot, entry.key) != lifted.id)
                entry.key: CellPalette.of(entry.value, numbersArePieces: true),
          },
          ghost: ghost,
          onTapCell: (key) => _tap(snapshot, key),
          cellScale: _cellScale,
          grabAt: (cell) => _grabAt(snapshot, cell),
          onGrabStarted: (grab) => setState(() => _lifted = grab),
          onGrabEnded: () => setState(() => _lifted = null),
          onDropCell: (key) {
            final lifted = _lifted;
            if (lifted != null) {
              _reposition(lifted, key);
            } else if (!snapshot.board.filledCells.containsKey(key)) {
              _tap(snapshot, key);
            }
          },
          onHoverCell: (key) {
            if (key != _hover) setState(() => _hover = key);
          },
        );
      },
      bottom: (snapshot) {
        final selected = _selected(snapshot);
        return GamePanel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.fitHint,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  IconButton.filled(
                    key: const ValueKey('rotate-left'),
                    tooltip: l10n.tooltipRotateLeft,
                    onPressed: selected == null
                        ? null
                        : () => setState(() => _rotation = (_rotation + 5) % 6),
                    icon: const PixelIcon(Icons.rotate_left_rounded),
                  ),
                  IconButton.filled(
                    key: const ValueKey('rotate-right'),
                    tooltip: l10n.tooltipRotateRight,
                    onPressed: selected == null
                        ? null
                        : () => setState(() => _rotation = (_rotation + 1) % 6),
                    icon: const PixelIcon(Icons.rotate_right_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final piece in snapshot.visiblePieces)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: PiecePreview(
                          key: ValueKey('tray-${piece.id}'),
                          components: piece.id == selected?.id
                              ? _rotated(piece)
                              : piece.components,
                          visual: CellVisual(fill: CellPalette.piece(piece.id)),
                          selected: piece.id == selected?.id,
                          onTap: () => _select(snapshot, piece.id),
                          dragData: piece.id,
                          dragScale: _cellScale,
                          onDragStarted: () => _select(snapshot, piece.id),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
