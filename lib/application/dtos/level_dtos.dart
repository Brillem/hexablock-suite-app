import '../../domain/game/level_id.dart';
import 'board_dtos.dart';

/// A level definition with its variant details.
final class LevelDto<TLevelDetails> {
  const LevelDto({
    required this.levelId,
    required this.initialBoard,
    required this.details,
  });

  final LevelID levelId;
  final BoardDto initialBoard;
  final TLevelDetails details;
}

final class FitLevelDetailsDto {
  FitLevelDetailsDto({
    required Iterable<PieceDto> pieces,
    required Iterable<int> maxMoves,
    required Iterable<int> maxTimeSeconds,
  }) : pieces = List.unmodifiable(pieces),
       maxMoves = List.unmodifiable(maxMoves),
       maxTimeSeconds = List.unmodifiable(maxTimeSeconds);

  final List<PieceDto> pieces;
  final List<int> maxMoves;
  final List<int> maxTimeSeconds;
}

final class SortLevelDetailsDto {
  SortLevelDetailsDto({
    required this.goalsTarget,
    required this.seed,
    required Iterable<String> colors,
  }) : colors = List.unmodifiable(colors);

  final int goalsTarget;
  final int seed;
  final List<String> colors;
}

/// One level of a level-based mode as the level selection shows it.
final class LevelEntryDto {
  const LevelEntryDto({
    required this.levelId,
    required this.locked,
    required this.completed,
    this.stars,
  });

  final LevelID levelId;

  /// Whether the player must complete the previous level first.
  final bool locked;
  final bool completed;

  /// The best Fit rating, or null for modes without stars.
  final int? stars;
}
