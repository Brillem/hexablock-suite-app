import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'cell_visual.dart';
import 'hex_board.dart';
import 'hex_layout.dart';

/// A tappable tray card that draws a piece with the shared [HexBoard].
///
/// With [dragData] the card can also be dragged onto a [HexBoard] that has
/// `onDropCell`. The piece is held by the cell the finger touched: that cell
/// stays under the finger, drawn at the board's [dragScale] so the piece
/// matches the board cells.
class PiecePreview extends StatefulWidget {
  const PiecePreview({
    super.key,
    required this.components,
    required this.visual,
    this.selected = false,
    this.onTap,
    this.size = 88,
    this.dragData,
    this.dragScale,
    this.onDragStarted,
    this.onDragEnded,
  });

  /// Relative `q,r` keys of the piece cells.
  final List<String> components;
  final CellVisual visual;
  final bool selected;
  final VoidCallback? onTap;
  final double size;

  /// The piece id carried by the drag, inside a [HexPieceDrag].
  final Object? dragData;

  /// The board scale (see `HexBoard.cellScale`) used for the dragged piece.
  final ValueNotifier<double>? dragScale;
  final VoidCallback? onDragStarted;
  final VoidCallback? onDragEnded;

  @override
  State<PiecePreview> createState() => _PiecePreviewState();
}

class _PiecePreviewState extends State<PiecePreview> {
  final _pieceKey = GlobalKey();
  String _grabbed = '0,0';
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _resetGrabbed();
  }

  @override
  void didUpdateWidget(PiecePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_dragging &&
        (widget.dragData != oldWidget.dragData ||
            !widget.components.contains(_grabbed))) {
      _resetGrabbed();
    }
  }

  void _resetGrabbed() {
    _grabbed = widget.components.isEmpty ? '0,0' : widget.components.first;
  }

  /// Remembers the piece cell nearest to the pointer, before a drag starts.
  void _grab(Offset global) {
    if (_dragging) return;
    final box = _pieceKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || widget.components.isEmpty) return;
    final bounds = HexLayout.bounds(widget.components);
    final scale = math.min(
      box.size.width / bounds.width,
      box.size.height / bounds.height,
    );
    final origin = box.size.center(Offset.zero) - bounds.center * scale;
    final unit = (box.globalToLocal(global) - origin) / scale;
    var nearest = widget.components.first;
    var distance = double.infinity;
    for (final key in widget.components) {
      final d = (HexLayout.center(key) - unit).distanceSquared;
      if (d < distance) {
        distance = d;
        nearest = key;
      }
    }
    _grabbed = nearest;
  }

  /// The piece, one chunky tile per cell. In the drag feedback it keeps
  /// the board scale instead of shrinking to make room for tall stacks.
  Widget _piece({Key? key, bool reserveSide = true}) => HexBoard(
    key: key,
    positions: widget.components,
    cells: {for (final key in widget.components) key: widget.visual},
    drawEmpty: false,
    reserveSide: reserveSide,
  );

  /// The piece at board scale, moved so the held cell sits on the pointer.
  ///
  /// Built when the drag starts, so it reads the board scale of that moment,
  /// not the one from the tray's last build.
  Widget _feedback() => Builder(builder: (_) => _feedbackNow());

  Widget _feedbackNow() {
    final bounds = HexLayout.bounds(widget.components);
    final boardScale = widget.dragScale?.value ?? 0;
    final scale = boardScale > 0
        ? boardScale
        : widget.size / math.max(bounds.width, bounds.height);
    final size = Size(bounds.width * scale, bounds.height * scale);
    final held =
        size.center(Offset.zero) +
        (HexLayout.center(_grabbed) - bounds.center) * scale;
    return IgnorePointer(
      child: Transform.translate(
        offset: -held,
        child: Opacity(
          opacity: 0.85,
          child: SizedBox.fromSize(
            size: size,
            child: _piece(reserveSide: false),
          ),
        ),
      ),
    );
  }

  void _endDrag() {
    if (!_dragging) return;
    _dragging = false;
    widget.onDragEnded?.call();
  }

  @override
  Widget build(BuildContext context) {
    final card = _card(context);
    final id = widget.dragData;
    if (id == null) return card;
    return Listener(
      onPointerDown: (event) => _grab(event.position),
      child: Draggable<HexPieceDrag>(
        key: ValueKey(id),
        data: HexPieceDrag.live(() => widget.dragData, () => _grabbed),
        affinity: Axis.vertical,
        // The feedback's top-left is the pointer: the held cell.
        dragAnchorStrategy: pointerDragAnchorStrategy,
        onDragStarted: () {
          _dragging = true;
          widget.onDragStarted?.call();
        },
        onDragCompleted: _endDrag,
        onDraggableCanceled: (_, _) => _endDrag(),
        onDragEnd: (_) => _endDrag(),
        feedback: _feedback(),
        childWhenDragging: Opacity(opacity: 0.35, child: card),
        child: card,
      ),
    );
  }

  Widget _card(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1030),
        border: Border.all(
          color: widget.selected
              ? const Color(0xFFF2B233)
              : const Color(0xFF0A0612),
          width: 3,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x99000000), offset: Offset(3, 3)),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: _piece(key: _pieceKey),
          ),
        ),
      ),
    );
  }
}
