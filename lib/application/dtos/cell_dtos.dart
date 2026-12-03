/// Identifies which details a [CellValueDto] carries.
enum CellValueKind { number, color, stack }

/// One cell value for the screen, with exactly one details DTO.
final class CellValueDto<TCellDetails> {
  const CellValueDto({required this.kind, required this.details});

  final CellValueKind kind;
  final TCellDetails details;
}

/// A Merge tile value or a Fit piece ID.
final class NumericCellDetailsDto {
  const NumericCellDetailsDto({required this.value});

  final int value;
}

/// A Lines tile color.
final class ColorCellDetailsDto {
  const ColorCellDetailsDto({required this.name});

  final String name;
}

/// A Sort stack, colors from bottom to top.
final class StackCellDetailsDto {
  StackCellDetailsDto({required Iterable<String> colors})
    : colors = List.unmodifiable(colors);

  final List<String> colors;
}
