import 'package:flutter/painting.dart';
import 'package:hexablock_suite/ui/board/cell_visual.dart';

/// Tile visuals for the board painter tests, one per tile kind.
abstract final class TileVisualMother {
  static const red = Color(0xFFE0343A);
  static const blue = Color(0xFF2F7DE1);
  static const gold = Color(0xFFF2B233);

  /// A flat Lines tile.
  static CellVisual cell() => const CellVisual(fill: red);

  /// A Merge tile showing its value.
  static CellVisual mergeValue() =>
      const CellVisual(fill: Color(0xFF3CC8D8), label: '8');

  /// A Sort stack, bottom to top: red, blue, gold.
  static CellVisual sortStack() =>
      const CellVisual(fill: gold, stack: [red, blue, gold]);

  /// A full Sort stack: ten chips, matching the default stack room.
  static CellVisual fullSortStack() => const CellVisual(
    fill: gold,
    stack: [red, red, red, blue, blue, blue, gold, gold, gold, gold],
  );

  /// A mixed Sort stack taller than ten total chips (five red under nine blue).
  static CellVisual tallMixedSortStack() => const CellVisual(
    fill: blue,
    stack: [
      red,
      red,
      red,
      red,
      red,
      blue,
      blue,
      blue,
      blue,
      blue,
      blue,
      blue,
      blue,
      blue,
    ],
  );

  /// The relative cells of a three-cell Fit piece.
  static const fitPiece = ['0,0', '1,0', '0,1'];

  /// A three-cell horizontal bar whose rightmost cell is two steps from `0,0`.
  static const threeCellBar = ['0,0', '1,0', '2,0'];

  /// A radius-one board: the center and its six neighbors.
  static const smallBoard = [
    '0,0',
    '1,0',
    '0,1',
    '-1,1',
    '-1,0',
    '0,-1',
    '1,-1',
  ];

  /// A radius-two board with room for multi-cell drags and projections.
  static final List<String> radiusTwoBoard = [
    for (var q = -2; q <= 2; q++)
      for (var r = -2; r <= 2; r++)
        if ((q + r).abs() <= 2) '$q,$r',
  ];
}
