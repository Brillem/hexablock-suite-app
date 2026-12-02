import '../geometry/coordinate.dart';
import 'board_builder.dart';
import 'i_board_shape_spec.dart';

final class RadiusBoardShape implements IBoardShapeSpec {
  const RadiusBoardShape(this._center, this._radius);

  final Coordinate _center;
  final int _radius;

  @override
  void applyTo<TCellValue>(BoardBuilder<TCellValue> builder) {
    builder.withRadius(_center, _radius);
  }
}
