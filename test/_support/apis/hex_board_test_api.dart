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

  // --- GIVEN ---

  Future<HexBoardTestApi> givenBoard(
    List<String> positions, {
    Map<String, CellVisual> cells = const {},
    bool tappable = false,
  }) async {
    await _pump(
      SizedBox(
        width: 300,
        height: 300,
        child: HexBoard(
          positions: positions,
          cells: cells,
          onTapCell: tappable ? _tapped.add : null,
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

  // --- THEN ---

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

  /// One side path, then one face path, cover the whole piece.
  void thenPieceIsOneBlock(Color face) {
    final side = _argb(ChunkyTiles.sideOf(face));
    final drawn = _drawn.where((c) => c == _argb(face) || c == side);
    expect(drawn, [side, _argb(face)]);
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
