import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/ui/board/cell_visual.dart';
import 'package:hexablock_suite/ui/board/chunky_tiles.dart';
import 'package:hexablock_suite/ui/board/hex_board.dart';
import 'package:hexablock_suite/ui/board/piece_preview.dart';

/// Testing API that pumps a [HexBoard] or a [PiecePreview] and reads what
/// the board painter draws.
final class HexBoardTestApi {
  HexBoardTestApi(this._tester);

  final WidgetTester _tester;
  final List<String> _tapped = [];
  final List<String?> _hovered = [];
  final List<String> _dropped = [];
  final List<Object> _grabbedIds = [];
  final _cellScale = ValueNotifier<double>(0);
  final GlobalKey _boardKey = GlobalKey();
  final GlobalKey _traySlotKey = GlobalKey();

  // --- GIVEN ---

  Future<HexBoardTestApi> givenBoard(
    List<String> positions, {
    Map<String, CellVisual> cells = const {},
    bool tappable = false,
    int stackRoom = 0,
  }) async {
    await _pump(
      SizedBox(
        width: 300,
        height: 300,
        child: HexBoard(
          key: _boardKey,
          positions: positions,
          cells: cells,
          stackRoom: stackRoom,
          onTapCell: tappable ? _tapped.add : null,
        ),
      ),
    );
    return this;
  }

  Future<HexBoardTestApi> givenBoardAndTrayPiece({
    required List<String> positions,
    required List<String> pieceComponents,
    required CellVisual visual,
    Object pieceId = 1,
  }) async {
    await _pump(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 300,
            height: 300,
            child: HexBoard(
              key: _boardKey,
              positions: positions,
              cellScale: _cellScale,
              onHoverCell: _hovered.add,
              onDropCell: _dropped.add,
            ),
          ),
          const SizedBox(height: 16),
          PiecePreview(
            key: _traySlotKey,
            components: pieceComponents,
            visual: visual,
            dragData: pieceId,
            dragScale: _cellScale,
          ),
        ],
      ),
    );
    return this;
  }

  Future<HexBoardTestApi> givenGrabbableBoard({
    required List<String> positions,
    required Map<String, Object> pieceByCell,
    required CellVisual visual,
  }) async {
    await _pump(
      SizedBox(
        width: 300,
        height: 300,
        child: HexBoard(
          key: _boardKey,
          positions: positions,
          cells: {for (final cell in pieceByCell.keys) cell: visual},
          onTapCell: _tapped.add,
          grabAt: (cell) {
            final id = pieceByCell[cell];
            if (id == null) return null;
            return BoardGrab(id: id, origin: cell, cells: {'0,0': visual});
          },
          onGrabStarted: (grab) => _grabbedIds.add(grab.id),
          onHoverCell: _hovered.add,
          onDropCell: _dropped.add,
        ),
      ),
    );
    return this;
  }

  Future<HexBoardTestApi> givenTrayPiece(
    List<String> components,
    CellVisual visual,
  ) async {
    await _pump(PiecePreview(components: components, visual: visual));
    return this;
  }

  Future<void> _pump(Widget child) => _tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: Center(child: child)),
    ),
  );

  // --- WHEN ---

  Future<HexBoardTestApi> whenBoardCenterIsTapped() async {
    await _tester.tapAt(_tester.getCenter(find.byType(HexBoard)));
    await _tester.pump();
    return this;
  }

  /// Presses the right edge of the tray preview (holding its rightmost cell)
  /// and drags immediately onto [targetCell] without pumping between down and
  /// move, reproducing a fast drag before a rebuild frame commits.
  Future<HexBoardTestApi> whenRightmostTrayCellIsDraggedQuicklyTo(
    String targetCell,
  ) async {
    final previewRect = _tester.getRect(find.byKey(_traySlotKey));
    final start = Offset(previewRect.right - 16, previewRect.center.dy);
    final target = HexBoard.cellGeometry(_boardKey, targetCell)!.center;
    final gesture = await _tester.startGesture(start);
    // Vertical delta crosses VerticalMultiDragGestureRecognizer's touch slop
    // before any frame rebuild runs.
    await gesture.moveBy(const Offset(0, -24));
    await _tester.pump();
    await gesture.moveTo(target);
    await _tester.pump();
    await gesture.up();
    await _tester.pump();
    return this;
  }

  /// Presses the center of the tray preview and drags immediately onto
  /// [targetCell] without pumping between down and move.
  Future<HexBoardTestApi> whenTrayPieceCenterIsDraggedQuicklyTo(
    String targetCell,
  ) async {
    final start = _tester.getCenter(find.byKey(_traySlotKey));
    final target = HexBoard.cellGeometry(_boardKey, targetCell)!.center;
    final gesture = await _tester.startGesture(start);
    await gesture.moveBy(const Offset(0, -24));
    await _tester.pump();
    await gesture.moveTo(target);
    await _tester.pump();
    await gesture.up();
    await _tester.pump();
    return this;
  }

  /// Touches the right edge of the tray preview (recording its grabbed cell)
  /// without dragging.
  Future<HexBoardTestApi> whenRightmostTrayCellIsTouched() async {
    final previewRect = _tester.getRect(find.byKey(_traySlotKey));
    final point = Offset(previewRect.right - 16, previewRect.center.dy);
    final gesture = await _tester.startGesture(point);
    await _tester.pump();
    await gesture.up();
    await _tester.pump();
    return this;
  }

  /// Drags the tray piece onto [targetCell] with a mouse pointer, drops it,
  /// and hovers on the same cell without an active drag.
  Future<HexBoardTestApi> whenTrayPieceIsDroppedWithMouseAndCursorHoversOver(
    String targetCell,
  ) async {
    final start = _tester.getCenter(find.byKey(_traySlotKey));
    final target = HexBoard.cellGeometry(_boardKey, targetCell)!.center;
    final mouse = await _tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: start);
    await _tester.pump();
    await mouse.down(start);
    await mouse.moveBy(const Offset(0, -24));
    await _tester.pump();
    await mouse.moveTo(target);
    await _tester.pump();
    await mouse.up();
    await _tester.pump();
    await mouse.moveTo(target + const Offset(1, 0));
    await _tester.pump();
    return this;
  }

  /// Drags directly from board [fromCell] to [toCell] without pumping between
  /// pointer down and pointer move.
  Future<HexBoardTestApi> whenBoardCellIsDraggedQuickly(
    String fromCell,
    String toCell,
  ) async {
    final from = HexBoard.cellGeometry(_boardKey, fromCell)!.center;
    final to = HexBoard.cellGeometry(_boardKey, toCell)!.center;
    final gesture = await _tester.startGesture(from);
    await gesture.moveTo(to);
    await _tester.pump();
    await gesture.up();
    await _tester.pump();
    return this;
  }

  // --- THEN ---

  void thenLastProjectionAndDropAnchorAre(String expectedAnchor) {
    final nonNullHovers = _hovered.whereType<String>().toList();
    expect(nonNullHovers, isNotEmpty);
    expect(nonNullHovers.last, expectedAnchor);
    expect(_dropped, isNotEmpty);
    expect(_dropped.last, expectedAnchor);
  }

  void thenGrabbedIdsAre(List<Object> expected) {
    expect(_grabbedIds, expected);
  }

  void thenDroppedCellsAre(List<String> expected) {
    expect(_dropped, expected);
  }

  void thenHoverIsClearedAfterDrop() {
    expect(_hovered, isNotEmpty);
    expect(_hovered.last, isNull);
  }

  /// [cell] is reported on screen at the board's center, with a radius that
  /// matches the drawn cell, inside the board's rect.
  void thenCellIsLocatedAtBoardCenter(String cell) {
    final geometry = HexBoard.cellGeometry(_boardKey, cell)!;
    final board = _tester.getRect(find.byType(HexBoard));
    expect(geometry.center, board.center);
    expect(geometry.board, board);
    expect(geometry.radius, closeTo(_emptyCell.height / 2, 0.5));
  }

  void thenCellIsNotLocated(String cell) =>
      expect(HexBoard.cellGeometry(_boardKey, cell), isNull);

  /// What the board painter draws, in order: the ARGB color of each path,
  /// and `text` for each paragraph.
  List<Object> get _drawn {
    final box = _tester.renderObject<RenderBox>(
      find
          .descendant(
            of: find.byType(HexBoard),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    final canvas = TestRecordingCanvas();
    box.paint(TestRecordingPaintingContext(canvas), Offset.zero);
    return [
      for (final call in canvas.invocations)
        if (call.invocation.memberName == #drawPath)
          (call.invocation.positionalArguments[1] as Paint).color.toARGB32()
        else if (call.invocation.memberName == #drawParagraph)
          text,
    ];
  }

  static const text = 'text';

  static int _argb(Color color) => color.toARGB32();

  /// A tile of [face] is drawn with its half-brightness side before it.
  void thenTileHasSideUnderFace(Color face) {
    expect(
      _drawn,
      containsAllInOrder([_argb(ChunkyTiles.sideOf(face)), _argb(face)]),
    );
  }

  /// Empty cells are drawn with the flat empty face and no side.
  void thenEmptyCellsAreFlat() {
    final drawn = _drawn;
    expect(drawn, contains(_argb(ChunkyTiles.emptyFace)));
    expect(
      drawn,
      isNot(contains(_argb(ChunkyTiles.sideOf(ChunkyTiles.emptyFace)))),
    );
  }

  /// The face is followed by the value: its dark shadow, then the text.
  void thenValueIsDrawnOverFace(Color face) {
    expect(_drawn, containsAllInOrder([_argb(face), text, text]));
  }

  /// Each piece cell is its own tile: one side and one face per cell.
  void thenPieceHasOneTilePerCell(Color face, int cells) {
    final side = _argb(ChunkyTiles.sideOf(face));
    final drawn = _drawn.where((c) => c == _argb(face) || c == side);
    expect(drawn, [
      for (var i = 0; i < cells; i++) ...[side, _argb(face)],
    ]);
  }

  /// Bounds of every path the board painter draws, with its ARGB color.
  List<(int, Rect)> get _paths {
    final box = _tester.renderObject<RenderBox>(
      find
          .descendant(
            of: find.byType(HexBoard),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    final canvas = TestRecordingCanvas();
    box.paint(TestRecordingPaintingContext(canvas), Offset.zero);
    return [
      for (final call in canvas.invocations)
        if (call.invocation.memberName == #drawPath)
          (
            (call.invocation.positionalArguments[1] as Paint).color.toARGB32(),
            (call.invocation.positionalArguments[0] as Path).getBounds(),
          ),
    ];
  }

  /// The bounds of the first empty cell's outline.
  Rect get _emptyCell {
    final paths = _paths;
    final face = paths.indexWhere((p) => p.$1 == _argb(ChunkyTiles.emptyFace));
    return paths[face - 1].$2;
  }

  /// The tile of [face], side included, fits the height of an empty cell.
  void thenTileFitsInsideItsCell(Color face) {
    final cell = _emptyCell;
    final side = _argb(ChunkyTiles.sideOf(face));
    final paths = _paths;
    final tile = [
      for (var i = 0; i < paths.length; i++)
        if (i + 1 < paths.length &&
            (paths[i + 1].$1 == side || paths[i + 1].$1 == _argb(face)))
          paths[i].$2,
    ].reduce((a, b) => a.expandToInclude(b));
    expect(tile.height, lessThanOrEqualTo(cell.height + 0.5));
  }

  /// The chips of the stack, sides included, are [cells] cell heights tall.
  void thenStackIsCellsTall(List<Color> layers, double cells) {
    final cell = _emptyCell;
    final colors = {
      for (final color in layers) ...[
        _argb(color),
        _argb(ChunkyTiles.sideOf(color)),
      ],
    };
    final paths = _paths;
    final chips = [
      for (var i = 0; i + 1 < paths.length; i++)
        if (colors.contains(paths[i + 1].$1)) paths[i].$2,
    ].reduce((a, b) => a.expandToInclude(b));
    expect(chips.height / cell.height, closeTo(cells, 0.02));
  }

  /// The chips of the stack stay within the top and bottom edges of the board.
  void thenStackStaysInsideBoardBox(List<Color> layers) {
    final colors = {
      for (final color in layers) ...[
        _argb(color),
        _argb(ChunkyTiles.sideOf(color)),
      ],
    };
    final paths = _paths;
    final chips = [
      for (var i = 0; i + 1 < paths.length; i++)
        if (colors.contains(paths[i + 1].$1)) paths[i].$2,
    ].reduce((a, b) => a.expandToInclude(b));
    final size = _tester.getSize(find.byType(HexBoard));
    expect(chips.top, greaterThanOrEqualTo(-0.5));
    expect(chips.bottom, lessThanOrEqualTo(size.height + 0.5));
  }

  /// Where the first empty cell is drawn, to compare two renders.
  Rect get firstCellBounds => _emptyCell;

  /// The first empty cell is drawn exactly at [before].
  void thenFirstCellIsStillAt(Rect before) {
    expect(_emptyCell, before);
  }

  /// The bottom chip of a stack is as wide as its cell.
  void thenBottomChipCoversItsCell(Color bottom) {
    final cell = _emptyCell;
    final paths = _paths;
    final side = paths.indexWhere(
      (p) => p.$1 == _argb(ChunkyTiles.sideOf(bottom)),
    );
    expect(paths[side - 1].$2.width, closeTo(cell.width, 0.5));
  }

  /// Each chip is drawn side then face, from the bottom chip up.
  void thenStackIsDrawnBottomUpWithSides(List<Color> layers) {
    expect(
      _drawn,
      containsAllInOrder([
        for (final color in layers) ...[
          _argb(ChunkyTiles.sideOf(color)),
          _argb(color),
        ],
      ]),
    );
  }

  void thenTappedCellsAre(List<String> keys) {
    expect(_tapped, keys);
  }
}
