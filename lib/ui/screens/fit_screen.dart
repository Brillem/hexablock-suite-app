import 'package:flutter/material.dart';

import '../../application/dtos/board_dtos.dart';
import '../../application/dtos/cell_dtos.dart';
import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/game/level_id.dart';
import '../board/cell_visual.dart';
import '../board/hex_board.dart';
import '../board/hex_layout.dart';
import '../board/piece_preview.dart';
import '../game/game_controller.dart';
import '../game/game_scaffold.dart';
import '../suite_scope.dart';
import '../widgets/pixel_icon.dart';

/// Hexa Fit: rotate pieces and fill the figure; tap a placed piece to lift it.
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??= GameController(
      SuiteScope.of(context),
      (suite) =>
          suite.startLevel.execute(StartLevelCommand(levelId: widget.levelId)),
    )..start();
  }

  @override
  void dispose() {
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

  void _select(GameSnapshotDto snapshot, int id) {
    setState(() {
      // Compare with the shown selection, which defaults to the first piece.
      if (_selected(snapshot)?.id != id) _rotation = 0;
      _selectedId = id;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Hexa Fit · Level ${widget.levelId.id}',
      controller: _controller!,
      showUndo: true,
      showRedo: true,
      victoryMessage: 'Figure complete!',
      nextAction: widget.nextAction,
      stats: (snapshot) => [
        (label: 'Score', value: '${snapshot.score}', icon: Icons.star_rounded),
        (label: 'Moves', value: '${snapshot.moves}', icon: Icons.touch_app),
        (
          label: 'Pieces left',
          value: '${snapshot.visiblePieces.length}',
          icon: Icons.extension_rounded,
        ),
      ],
      board: (snapshot) {
        final selected = _selected(snapshot);
        final hover = _hover;
        final ghost = <String, Color>{};
        if (selected != null &&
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
              entry.key: CellPalette.of(entry.value, numbersArePieces: true),
          },
          ghost: ghost,
          onTapCell: (key) => _tap(snapshot, key),
          // A drag only places; lifting a piece stays a deliberate tap.
          cellScale: _cellScale,
          onDropCell: (key) {
            if (!snapshot.board.filledCells.containsKey(key)) {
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
                      'Drag a piece onto the figure or tap to place · tap a placed piece to lift it',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  IconButton.filled(
                    key: const ValueKey('rotate-left'),
                    tooltip: 'Rotate left',
                    onPressed: selected == null
                        ? null
                        : () => setState(() => _rotation = (_rotation + 5) % 6),
                    icon: const PixelIcon(Icons.rotate_left_rounded),
                  ),
                  IconButton.filled(
                    key: const ValueKey('rotate-right'),
                    tooltip: 'Rotate right',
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
