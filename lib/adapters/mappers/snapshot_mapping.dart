import '../../application/dtos/board_dtos.dart';
import '../../application/dtos/cell_dtos.dart';
import '../../domain/board/i_board.dart';
import '../../domain/cells/color.dart';
import '../../domain/pieces/piece.dart';
import 'hex_keys.dart';

/// Shared projections from domain boards and pieces to DTOs.
abstract final class SnapshotMapping {
  static BoardDto board<T>(
    IBoard<T> board,
    CellValueDto<Object> Function(T value) cell,
  ) {
    final filled = <String, CellValueDto<Object>>{};
    for (final position in board.getPositions()) {
      final value = board.getValue(position);
      if (value != null) filled[HexKeys.encode(position)] = cell(value);
    }
    return BoardDto(
      geometryKey: HexKeys.geometryKey,
      positions: board.getPositions().map(HexKeys.encode),
      filledCells: filled,
    );
  }

  static PieceDto piece<T>(
    Piece<T> piece,
    CellValueDto<Object> Function(T value) cell,
  ) => PieceDto(
    id: piece.id,
    anchor: HexKeys.encode(piece.anchor),
    components: piece.getComponents().map(HexKeys.encode),
    value: cell(piece.getValue()),
  );

  static CellValueDto<Object> color(Color color) => CellValueDto<Object>(
    kind: CellValueKind.color,
    details: ColorCellDetailsDto(name: color.name),
  );

  static CellValueDto<Object> number(int value) => CellValueDto<Object>(
    kind: CellValueKind.number,
    details: NumericCellDetailsDto(value: value),
  );
}
