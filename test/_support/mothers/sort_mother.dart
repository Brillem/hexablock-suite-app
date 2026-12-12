import 'package:hexablock_suite/domain/board/board_builder.dart';
import 'package:hexablock_suite/domain/board/i_board.dart';
import 'package:hexablock_suite/domain/cells/color.dart';
import 'package:hexablock_suite/domain/cells/stack.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';
import 'package:hexablock_suite/domain/game/level_id.dart';
import 'package:hexablock_suite/domain/geometry/coordinate.dart';
import 'package:hexablock_suite/domain/geometry/hex_coord.dart';
import 'package:hexablock_suite/domain/geometry/hex_geometry.dart';
import 'package:hexablock_suite/domain/pieces/piece.dart';
import 'package:hexablock_suite/domain/pieces/piece_source.dart';
import 'package:hexablock_suite/domain/variants/sort/sort_context.dart';
import 'package:hexablock_suite/domain/variants/sort/sort_piece_factory.dart';

/// Fresh Hexa Sort domain fixtures for unit tests.
abstract final class SortMother {
  static const geometry = HexGeometry();
  static const levelId = LevelID(HexaModes.hexaSort, 1);

  static const leftCell = HexCoord(-1, 0);
  static const centerCell = HexCoord(0, 0);
  static const rightCell = HexCoord(1, 0);
  static const topNeighborOfLeft = HexCoord(-1, -1);
  static const bottomNeighborOfCenter = HexCoord(0, 1);

  static const playablePieceId = 1;

  /// Builds a stack from bottom-to-top color runs, e.g. `[(red, 1), (blue, 9)]`.
  static Stack stackOf(List<(Color, int)> runs) =>
      Stack([for (final (color, count) in runs) ...List.filled(count, color)]);

  static Piece<Stack> pieceOf(
    List<(Color, int)> runs, {
    int id = playablePieceId,
  }) => Piece<Stack>(
    id: id,
    anchor: const HexCoord(0, 0),
    value: stackOf(runs),
    components: const <Coordinate>[HexCoord(0, 0)],
  );

  static IBoard<Stack> board({
    int radius = 2,
    Map<Coordinate, Stack> initialStacks = const {},
  }) {
    final builder = BoardBuilder<Stack>(
      geometry: geometry,
      copyCellValue: (stack) => stack.clone(),
    ).withRadius(const HexCoord(0, 0), radius);
    for (final entry in initialStacks.entries) {
      builder.setInitialValue(entry.key, entry.value);
    }
    return builder.build();
  }

  static SortContext context({
    Map<Coordinate, Stack> initialStacks = const {},
    required List<Piece<Stack>> tray,
    int goalsTarget = 5,
    int goalsDone = 0,
  }) => SortContext(
    board: board(initialStacks: initialStacks),
    tray: tray,
    goalsTarget: goalsTarget,
    goalsDone: goalsDone,
    levelID: levelId,
  );

  static PieceSource<Stack> refillSource() => _FixedSortPieceSource();
}

final class _FixedSortPieceSource extends PieceSource<Stack> {
  _FixedSortPieceSource()
    : super(SortPieceFactory(SortMother.geometry, const [Color.yellow]));

  var _nextId = 100;

  @override
  List<Piece<Stack>> getNextPieces() => [
    for (var i = 0; i < 3; i++)
      SortMother.pieceOf([(Color.yellow, 2)], id: _nextId++),
  ];
}
