/// Something that happened during one move, for sounds and effects.
///
/// Cell keys follow the geometry, e.g. `q,r`.
sealed class GameEventDto {
  const GameEventDto();
}

/// A piece covered [numberOfCells] cells.
final class PiecePlacedDto extends GameEventDto {
  const PiecePlacedDto({required this.numberOfCells});

  final int numberOfCells;
}

/// Two Merge tiles fused into [value] at [at].
final class TilesMergedDto extends GameEventDto {
  const TilesMergedDto({required this.value, required this.at});

  final int value;
  final String at;
}

/// The Merge run reached its goal tile of [value] for the first time; the
/// run goes on.
final class GoalReachedDto extends GameEventDto {
  const GoalReachedDto({required this.value});

  final int value;
}

/// A Lines line left the board.
final class LineClearedDto extends GameEventDto {
  LineClearedDto({required Iterable<String> cells})
    : cells = List.unmodifiable(cells);

  final List<String> cells;
}

/// A Sort stack of [color] was completed at [at] and left the board.
final class StackCompletedDto extends GameEventDto {
  const StackCompletedDto({required this.color, required this.at});

  final String color;
  final String at;
}

/// [amount] tiles of [color] moved from the Sort stack at [from] onto [to].
final class StackTransferredDto extends GameEventDto {
  const StackTransferredDto({
    required this.from,
    required this.to,
    required this.color,
    required this.amount,
  });

  final String from;
  final String to;
  final String color;
  final int amount;
}

/// A Merge tile of [value] slid from [from] to [to], before any fusion.
final class TileSlidDto extends GameEventDto {
  const TileSlidDto({
    required this.from,
    required this.to,
    required this.value,
  });

  final String from;
  final String to;
  final int value;
}
