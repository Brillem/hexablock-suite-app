/// A cell value that can be rendered on a game board.
sealed class CellValueDto {
  const CellValueDto();
}

/// A Merge tile value or a Fit piece ID.
final class NumericCellDetailsDto extends CellValueDto {
  const NumericCellDetailsDto({required this.value});

  final int value;
}

/// A Lines tile color.
final class ColorCellDetailsDto extends CellValueDto {
  const ColorCellDetailsDto({required this.name});

  final String name;
}

/// A Sort stack, colors from bottom to top.
final class StackCellDetailsDto extends CellValueDto {
  StackCellDetailsDto({required Iterable<String> colors})
    : colors = List.unmodifiable(colors);

  final List<String> colors;
}
