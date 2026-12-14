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
import '../game/game_hud.dart';
import '../game/game_records.dart';
import '../suite_scope.dart';
import '../tutorial/tutorial_overlay.dart';
import '../tutorial/tutorial_targets.dart';
import '../theme/retro_palette.dart';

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
  GameRecord? _record;
  int? _selectedId;
  int _rotation = 0;
  final _boardKey = GlobalKey();
  final _rotateKey = GlobalKey();
  final _rotateLeftKey = GlobalKey();

  /// One key per tray slot, so the tutorial can point at any piece.
  final _pieceKeys = <int, GlobalKey>{};

  GlobalKey _pieceKey(int index) => _pieceKeys[index] ??= GlobalKey();
  String? _hover;
  bool _draggingTray = false;

  /// The placed piece being dragged across the board, if any.
  BoardGrab? _lifted;

  void _clearDragPreview() {
    if (!_draggingTray && _hover == null) return;
    setState(() {
      _draggingTray = false;
      _hover = null;
    });
  }

  /// The attempt time shown to the player. The score uses the game's own
  /// clock, which starts with the attempt just like this one.
  final _clock = Stopwatch();

  /// Seconds the attempt already had when it was resumed from a save.
  int _clockOffset = 0;
  Timer? _ticker;
  bool _restarting = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final suite = SuiteScope.of(context);
    _record ??= FitLevelRecord(suite, widget.levelId);
    // Assigned before starting: start() notifies _syncClock, which reads it.
    if (_controller == null) {
      _controller = GameController(
        suite,
        (suite) => suite.startLevel.execute(
          StartLevelCommand(levelId: widget.levelId),
        ),
        resumes: HexaModes.hexaFit,
        level: widget.levelId,
      )..addListener(_syncClock);
      _controller!.start();
    }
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
      _clockOffset = _controller!.resumedSeconds ?? 0;
      _clock.start();
    }
    if (snapshot.outcome != GameOutcome.playing) _clock.stop();
  }

  /// Stops the clock while the pause menu is open.
  void _onPaused(bool paused) {
    final snapshot = _controller?.snapshot;
    if (paused) {
      _clock.stop();
    } else if (snapshot != null && snapshot.outcome == GameOutcome.playing) {
      _clock.start();
    }
  }

  Future<void> _undo() async {
    final error = await _controller!.undo();
    if (mounted) showMoveError(context, error);
  }

  Future<void> _redo() async {
    final error = await _controller!.redo();
    if (mounted) showMoveError(context, error);
  }

  /// Pieces on the board out of all pieces of the level.
  String _pieces(GameSnapshotDto snapshot) {
    final placed = {
      for (final cell in snapshot.board.filledCells.values)
        if (cell.details case NumericCellDetailsDto(:final value)) value,
    }.length;
    return '$placed/${placed + snapshot.visiblePieces.length}';
  }

  String get _time {
    final seconds = _clockOffset + _clock.elapsed.inSeconds;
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
        _draggingTray = false;
        _hover = null;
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
      title: l10n.modeLevel('Fit', '${widget.levelId.id}'),
      modeName: 'Hexa Fit',
      accent: ModeAccent.fit,
      caption: l10n.levelTitle('Hexa Fit', widget.levelId.id),
      inLevel: true,
      controller: _controller!,
      nextAction: widget.nextAction,
      record: _record,
      onPausedChanged: _onPaused,
      tutorial: _tutorial(l10n),
      endStats: (_) => [GameStat(label: l10n.statTime, value: _time)],
      stats: (snapshot) => [
        GameStat(label: l10n.statScore, value: '${snapshot.score}', gold: true),
        GameStat(label: l10n.statMoves, value: '${snapshot.moves}'),
        GameStat(label: l10n.statTime, value: _time),
        GameStat(label: l10n.statPieces, value: _pieces(snapshot)),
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
        } else if (_draggingTray &&
            selected != null &&
            hover != null &&
            !snapshot.board.filledCells.containsKey(hover)) {
          final fill = CellPalette.piece(selected.id);
          for (final c in _rotated(selected)) {
            ghost[HexLayout.add(hover, c)] = fill;
          }
        }
        return HexBoard(
          key: _boardKey,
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
          onGrabEnded: () => setState(() {
            _lifted = null;
            _hover = null;
          }),
          onDropCell: (key) {
            final lifted = _lifted;
            _clearDragPreview();
            if (lifted != null) {
              _reposition(lifted, key);
            } else if (!snapshot.board.filledCells.containsKey(key)) {
              _tap(snapshot, key);
            }
          },
          onHoverCell: (key) {
            final next = (_draggingTray || _lifted != null) ? key : null;
            if (next != _hover) setState(() => _hover = next);
          },
        );
      },
      bottom: (snapshot) {
        final selected = _selected(snapshot);
        return GamePanel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final (index, piece) in snapshot.visiblePieces.indexed)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 7),
                        child: PiecePreview(
                          key: _pieceKey(index),
                          components: piece.id == selected?.id
                              ? _rotated(piece)
                              : piece.components,
                          visual: CellVisual(fill: CellPalette.piece(piece.id)),
                          selected: piece.id == selected?.id,
                          onTap: () => _select(snapshot, piece.id),
                          dragData: piece.id,
                          dragScale: _cellScale,
                          onDragStarted: () {
                            _select(snapshot, piece.id);
                            setState(() => _draggingTray = true);
                          },
                          onDragEnded: _clearDragPreview,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ActionTile(
                      key: const ValueKey('fit-undo'),
                      label: 'UNDO',
                      tooltip: l10n.tooltipUndo,
                      icon: Icons.undo_rounded,
                      onPressed: snapshot.canUndo ? _undo : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ActionTile(
                      key: const ValueKey('fit-redo'),
                      label: 'REDO',
                      tooltip: l10n.tooltipRedo,
                      icon: Icons.redo_rounded,
                      onPressed: snapshot.canRedo ? _redo : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    key: _rotateLeftKey,
                    child: ActionTile(
                      key: const ValueKey('rotate-left'),
                      label: 'ROT L',
                      tooltip: l10n.tooltipRotateLeft,
                      icon: Icons.rotate_left_rounded,
                      iconColor: RetroPalette.gold,
                      onPressed: selected == null ? null : () => _rotate(5),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    key: _rotateKey,
                    child: ActionTile(
                      key: const ValueKey('rotate-right'),
                      label: 'ROT R',
                      tooltip: l10n.tooltipRotateRight,
                      icon: Icons.rotate_right_rounded,
                      iconColor: RetroPalette.gold,
                      onPressed: selected == null ? null : () => _rotate(1),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _rotate(int steps) =>
      setState(() => _rotation = (_rotation + steps) % 6);

  /// Level 1 is the tutorial: it walks through a solution piece by piece,
  /// pointing at the rotate button whenever the held piece must turn, until
  /// the figure is filled. Later levels have none.
  TutorialSpec? _tutorial(AppLocalizations l10n) {
    if (widget.levelId.id != 1) return null;
    final step = _tutorialStep();
    return TutorialSpec(
      id: 'fit-1',
      cue: step?.turn != null ? l10n.tutorialRotate : l10n.tutorialDrag,
      completes: (_, snapshot) => snapshot.outcome == GameOutcome.victory,
      locate: () {
        final step = _tutorialStep();
        if (step == null) return null;
        final turn = step.turn;
        if (turn != null) {
          return TutorialTargets.tap(buttonKey: turn, boardKey: _boardKey);
        }
        return TutorialTargets.drag(
          pieceKey: _pieceKey(step.slot),
          boardKey: _boardKey,
          cells: step.cells,
        );
      },
    );
  }

  /// The next tutorial step for the held piece: the rotate button to press
  /// ([turn]) while its rotation differs from the solution's, else the
  /// [cells] to drag it from tray [slot] onto. Null when no solution is left.
  ({GlobalKey? turn, int slot, List<String> cells})? _tutorialStep() {
    final snapshot = _controller?.snapshot;
    if (snapshot == null) return null;
    final held = _selected(snapshot);
    if (held == null) return null;
    final solution = TutorialTargets.fitSolution(
      positions: snapshot.board.positions,
      filled: snapshot.board.filledCells.keys.toSet(),
      pieces: [
        for (final p in snapshot.visiblePieces)
          (id: p.id, components: p.components),
      ],
      preferred: {held.id: _rotation},
    );
    final place = solution?.firstWhere((p) => p.id == held.id);
    if (place == null) return null;
    final turns = (place.rotation - _rotation) % 6;
    return (
      turn: turns == 0 ? null : (turns <= 3 ? _rotateKey : _rotateLeftKey),
      slot: snapshot.visiblePieces.indexOf(held),
      cells: place.cells,
    );
  }
}
