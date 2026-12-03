import 'cell_dtos.dart';

/// The board for the screen. Keys follow the geometry, e.g. `q,r`.
final class BoardDto {
  BoardDto({
    required this.geometryKey,
    required Iterable<String> positions,
    required Map<String, CellValueDto<Object>> filledCells,
  }) : positions = List.unmodifiable(positions),
       filledCells = Map.unmodifiable(filledCells);

  final String geometryKey;
  final List<String> positions;
  final Map<String, CellValueDto<Object>> filledCells;
}

/// A piece offered to the player.
final class PieceDto {
  PieceDto({
    required this.id,
    required this.anchor,
    required Iterable<String> components,
    required this.value,
  }) : components = List.unmodifiable(components);

  final int id;
  final String anchor;
  final List<String> components;
  final CellValueDto<Object> value;
}
