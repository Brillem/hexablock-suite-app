import 'package:flutter/material.dart';

import '../../application/dtos/board_dtos.dart';
import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../infrastructure/hexa_suite_composition.dart';
import '../board/cell_visual.dart';
import '../board/hex_board.dart';
import '../board/hex_layout.dart';
import '../board/piece_preview.dart';
import '../game/game_controller.dart';
import '../game/game_scaffold.dart';
import '../suite_scope.dart';

/// A tray game (Lines and Sort): pick a tray piece, tap a cell to place it.
class TrayGameScreen extends StatefulWidget {
  const TrayGameScreen({
    super.key,
    required this.title,
    required this.start,
    required this.stats,
    this.victoryMessage = 'You won!',
    this.defeatMessage = 'The board is full.',
    this.nextAction,
  });

  final String title;
  final Future<StartGameDto> Function(HexaSuiteComposition suite) start;
  final List<GameStat> Function(GameSnapshotDto snapshot) stats;
  final String victoryMessage;
  final String defeatMessage;
  final EndAction? nextAction;

  @override
  State<TrayGameScreen> createState() => _TrayGameScreenState();
}

class _TrayGameScreenState extends State<TrayGameScreen> {
  final _cellScale = ValueNotifier<double>(0);
  GameController? _controller;
  int? _selectedId;
  String? _hover;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??= GameController(SuiteScope.of(context), widget.start)
      ..start();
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

  Future<void> _place(GameSnapshotDto snapshot, String anchor) async {
    final piece = _selected(snapshot);
    if (piece == null) return;
    final error = await _controller!.move(
      PlacePieceDto(pieceId: piece.id, anchor: anchor),
    );
    if (!mounted) return;
    showMoveError(context, error);
    if (error == null) setState(() => _selectedId = null);
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: widget.title,
      controller: _controller!,
      stats: widget.stats,
      victoryMessage: widget.victoryMessage,
      defeatMessage: widget.defeatMessage,
      nextAction: widget.nextAction,
      board: (snapshot) {
        final selected = _selected(snapshot);
        final hover = _hover;
        final ghost = <String, Color>{};
        if (selected != null && hover != null) {
          final fill = CellPalette.of(selected.value).fill;
          for (final component in selected.components) {
            ghost[HexLayout.add(hover, component)] = fill;
          }
        }
        return HexBoard(
          positions: snapshot.board.positions,
          cells: {
            for (final entry in snapshot.board.filledCells.entries)
              entry.key: CellPalette.of(entry.value),
          },
          ghost: ghost,
          onTapCell: (key) => _place(snapshot, key),
          cellScale: _cellScale,
          onDropCell: (key) => _place(snapshot, key),
          onHoverCell: (key) {
            if (key != _hover) setState(() => _hover = key);
          },
        );
      },
      bottom: (snapshot) {
        final selected = _selected(snapshot);
        return GamePanel(
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final piece in snapshot.visiblePieces)
                PiecePreview(
                  key: ValueKey('tray-${piece.id}'),
                  components: piece.components,
                  visual: CellPalette.of(piece.value),
                  selected: piece.id == selected?.id,
                  onTap: () => setState(() => _selectedId = piece.id),
                  dragData: piece.id,
                  dragScale: _cellScale,
                  onDragStarted: () => setState(() => _selectedId = piece.id),
                ),
            ],
          ),
        );
      },
    );
  }
}
