import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import 'board_dtos.dart';
import 'command_dtos.dart';

/// A level definition with its variant details.
sealed class LevelDto implements StartGameInput {
  LevelDto({required this.levelId, required this.initialBoard}) {
    if (levelId.mode != mode) {
      throw ArgumentError.value(levelId, 'levelId', 'Expected ${mode.name}');
    }
  }
  final LevelID levelId;
  final BoardDto initialBoard;
}

final class FitLevelDto extends LevelDto {
  @override
  HexaModes get mode => HexaModes.hexaFit;

  FitLevelDto({
    required super.levelId,
    required super.initialBoard,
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

final class SortLevelDto extends LevelDto {
  @override
  HexaModes get mode => HexaModes.hexaSort;

  SortLevelDto({
    required super.levelId,
    required super.initialBoard,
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
