import 'board_builder.dart';

abstract interface class IBoardShapeSpec {
  void applyTo<TCellValue>(BoardBuilder<TCellValue> builder);
}
