import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/ui/home/chunky_figure.dart';

void main() {
  group('ChunkyFigure', () {
    testWidgets(
      'should_draw_each_cell_as_its_own_tile_when_a_block_figure_has_several_cells',
      (tester) async {
        // Arrange
        const face = Color(0xFF9CC3F5);
        const cells = [(0, 0), (1, 0), (0, 1)];

        // Act
        await tester.pumpWidget(
          const Center(
            child: SizedBox(
              width: 120,
              height: 120,
              child: ChunkyFigure.block(cells: cells, color: face),
            ),
          ),
        );

        // Assert
        final drawn = _drawnColors(tester);
        final faces = drawn.where((c) => c == face.toARGB32()).length;
        final tiles = <int>[
          for (var i = 0; i + 1 < drawn.length; i++)
            if (drawn[i + 1] == face.toARGB32()) drawn[i],
        ];
        expect(faces, cells.length);
        // Every face is drawn right after its own outline.
        expect(tiles, everyElement(const Color(0xFF0A0612).toARGB32()));
      },
    );
  });
}

/// The ARGB color of every path the figure painter draws, in order.
List<int> _drawnColors(WidgetTester tester) {
  final box = tester.renderObject<RenderBox>(
    find
        .descendant(
          of: find.byType(ChunkyFigure),
          matching: find.byType(CustomPaint),
        )
        .first,
  );
  final canvas = TestRecordingCanvas();
  box.paint(TestRecordingPaintingContext(canvas), Offset.zero);
  return [
    for (final call in canvas.invocations)
      if (call.invocation.memberName == #drawPath)
        (call.invocation.positionalArguments[1] as Paint).color.toARGB32(),
  ];
}
