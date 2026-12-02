import 'i_board.dart';

abstract interface class IBuilder<TCellValue> {
  IBoard<TCellValue> build();
}
