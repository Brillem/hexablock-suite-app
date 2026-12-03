import '../../application/dtos/board_dtos.dart';
import '../../domain/board/custom_board_shape.dart';
import 'hex_keys.dart';

/// Turns a level's board DTO into a domain board shape.
abstract final class LevelBoardMapping {
  static CustomBoardShape shape(BoardDto board) =>
      CustomBoardShape(board.positions.map(HexKeys.parse));
}
