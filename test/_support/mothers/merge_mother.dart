import 'package:hexablock_suite/domain/board/i_board.dart';
import 'package:hexablock_suite/domain/geometry/hex_coord.dart';
import 'package:hexablock_suite/domain/geometry/hex_direction.dart';
import 'package:hexablock_suite/domain/geometry/hex_geometry.dart';
import 'package:hexablock_suite/domain/variants/merge/merge_config.dart';
import 'package:hexablock_suite/domain/variants/merge/merge_factory.dart';

/// Builds Hexa Merge boards with chosen tiles on the radius-2 board.
abstract final class MergeMother {
  static const geometry = HexGeometry();
  static const goal = 256;
  static const right = HexDirection.right;

  /// Two pairs of 128 on separate rows: each slide right makes a 256.
  static const firstPair = (HexCoord(-2, 0), HexCoord(-1, 0));
  static const secondPair = (HexCoord(-2, 2), HexCoord(-1, 2));

  static MergeConfig config({int targetValue = goal}) =>
      MergeConfig(seed: 7, targetValue: targetValue);

  static IBoard<int> boardWith(Map<HexCoord, int> tiles) {
    final board = MergeFactory(geometry).createBoard(config());
    for (final entry in tiles.entries) {
      board.setValue(entry.key, entry.value);
    }
    return board;
  }

  static Map<HexCoord, int> twoPairsOf128() => {
    firstPair.$1: 128,
    firstPair.$2: 128,
    secondPair.$1: 128,
    secondPair.$2: 128,
  };

  /// A full board where no two neighbours match, so no slide is left.
  ///
  /// Neighbouring cells always differ in `(q - r) mod 3`.
  static Map<HexCoord, int> lockedBoard() => {
    for (final cell in geometry.getCellsInRadius(const HexCoord(0, 0), 2))
      cell: const [2, 4, 8][(cell.q - cell.r) % 3],
  };
}
