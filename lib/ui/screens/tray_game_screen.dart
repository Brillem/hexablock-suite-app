import 'package:flutter/material.dart';

import '../../application/dtos/board_dtos.dart';
import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/event_dtos.dart';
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

class _TrayGameScreenState extends State<TrayGameScreen>
    with SingleTickerProviderStateMixin {
  /// How long the landing bounce and the line burst last.
  static const effectDuration = Duration(milliseconds: 420);

  late final _effect = AnimationController(
    vsync: this,
    duration: effectDuration,
  )..addListener(() => setState(() {}));

  /// Cells of the last placed piece, which bounce as they land.
  Set<String> _landed = const {};

  /// Cells of the lines cleared by the last move, which burst.
  Set<String> _cleared = const {};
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
    _effect.dispose();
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
    if (error != null) return;
    final events = _controller!.lastEvents;
    setState(() {
      _selectedId = null;
      _cleared = {
        for (final line in events.whereType<LineClearedDto>()) ...line.cells,
      };
      _landed = {
        for (final component in piece.components)
          HexLayout.add(anchor, component),
      }.difference(_cleared);
    });
    _effect.forward(from: 0);
  }

  /// The bounce of a landed cell: it grows from 60 % and overshoots a bit.
  Map<String, double> get _pop {
    if (!_effect.isAnimating) return const {};
    final t = (_effect.value / 0.5).clamp(0.0, 1.0);
    final scale = 0.6 + 0.4 * Curves.easeOutBack.transform(t);
    return {for (final key in _landed) key: scale};
  }

  Map<String, double> get _flash {
    if (!_effect.isAnimating) return const {};
    final strength = 1 - Curves.easeIn.transform(_effect.value);
    return {for (final key in _cleared) key: strength};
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
          pop: _pop,
          flash: _flash,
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
