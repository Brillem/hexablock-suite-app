import '../../board/custom_board_shape.dart';
import '../../game/hexa_modes.dart';
import '../../game/level_id.dart';
import '../../geometry/hex_coord.dart';
import '../../pieces/piece.dart';
import 'fit_level.dart';

/// Hand-designed sample levels of Hexa Fit, from easiest to hardest.
///
/// Each level documents one known solution as `piece @ anchor, steps`, where
/// steps are clockwise 60° rotations from the defined orientation.
abstract final class FitLevels {
  /// A four-cell rhombus filled by two dominoes.
  ///
  /// Solution: 1 @ (0,0), 0; 2 @ (0,1), 5.
  static final rhombus = FitLevel(
    levelID: const LevelID(HexaModes.hexaFit, 1),
    boardShape: CustomBoardShape(const [
      HexCoord(0, 0),
      HexCoord(1, 0),
      HexCoord(0, 1),
      HexCoord(1, 1),
    ]),
    pieces: [
      _piece(1, const [HexCoord(0, 0), HexCoord(1, 0)]),
      _piece(2, const [HexCoord(0, 0), HexCoord(0, 1)]),
    ],
    maxMoves: const [2, 3, 5],
    maxTimeSeconds: const [20, 40, 90],
  );

  /// A radius-1 hexagon filled by a straight triomino and two dominoes.
  ///
  /// Solution: 1 @ (-1,0), 0; 2 @ (0,-1), 0; 3 @ (-1,1), 5.
  static final hexagon = FitLevel(
    levelID: const LevelID(HexaModes.hexaFit, 2),
    boardShape: CustomBoardShape(const [
      HexCoord(0, 0),
      HexCoord(1, 0),
      HexCoord(-1, 0),
      HexCoord(0, -1),
      HexCoord(1, -1),
      HexCoord(0, 1),
      HexCoord(-1, 1),
    ]),
    pieces: [
      _piece(1, const [HexCoord(0, 0), HexCoord(1, 0), HexCoord(2, 0)]),
      _piece(2, const [HexCoord(0, 0), HexCoord(1, 0)]),
      _piece(3, const [HexCoord(0, 0), HexCoord(0, 1)]),
    ],
    maxMoves: const [3, 4, 6],
    maxTimeSeconds: const [30, 60, 120],
  );

  /// A 3x3 parallelogram filled by three different triominoes.
  ///
  /// Solution: 1 @ (0,0), 0; 2 @ (0,1), 0; 3 @ (2,1), 5.
  static final parallelogram = FitLevel(
    levelID: const LevelID(HexaModes.hexaFit, 3),
    boardShape: CustomBoardShape([
      for (var r = 0; r < 3; r++)
        for (var q = 0; q < 3; q++) HexCoord(q, r),
    ]),
    pieces: [
      _piece(1, const [HexCoord(0, 0), HexCoord(1, 0), HexCoord(2, 0)]),
      _piece(2, const [HexCoord(0, 0), HexCoord(1, 0), HexCoord(0, 1)]),
      _piece(3, const [HexCoord(0, 0), HexCoord(-1, 0), HexCoord(-1, 1)]),
    ],
    maxMoves: const [3, 5, 8],
    maxTimeSeconds: const [45, 90, 180],
  );

  static final all = List<FitLevel>.unmodifiable([
    rhombus,
    hexagon,
    parallelogram,
  ]);

  static Piece<int> _piece(int id, List<HexCoord> components) => Piece<int>(
    id: id,
    anchor: const HexCoord(0, 0),
    value: id,
    components: components,
  );
}
