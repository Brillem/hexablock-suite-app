import '../geometry/coordinate.dart';
import 'board_builder.dart';
import 'i_board_shape_spec.dart';

final class CustomBoardShape implements IBoardShapeSpec {
  CustomBoardShape(Iterable<Coordinate> cells)
    : _cells = List.unmodifiable(cells);

  final List<Coordinate> _cells;

  @override
  void applyTo<TCellValue>(BoardBuilder<TCellValue> builder) {
    for (final coord in _cells) {
      builder.addCell(coord);
    }
  }
}
