import '../board/i_board_shape_spec.dart';
import '../game/level_id.dart';
import '../geometry/coordinate.dart';

/// A designed level read from a level definition (Fit and Sort).
abstract class ILevel<TCellValue> {
  ILevel({
    required this.levelID,
    required this.boardShape,
    Map<Coordinate, TCellValue> initialValues = const {},
  }) : initialValues = Map.unmodifiable(initialValues);

  final LevelID levelID;
  final IBoardShapeSpec boardShape;
  final Map<Coordinate, TCellValue> initialValues;
}
