import '../../domain/game/game_outcome.dart';
import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import 'board_dtos.dart';
import 'event_dtos.dart';

/// Variant-specific values, with exactly one details DTO.
final class VariantStateDto<TVariantDetails> {
  const VariantStateDto({required this.details});

  final TVariantDetails details;
}

final class LinesStateDetailsDto {
  const LinesStateDetailsDto({required this.streak});

  final int streak;
}

final class MergeStateDetailsDto {
  const MergeStateDetailsDto({
    required this.targetValue,
    required this.spawnEvery,
    this.goalReached = false,
  });

  /// The goal tile; reaching it does not end the run.
  final int targetValue;

  /// Whether this run has reached [targetValue]; play goes on after it.
  final bool goalReached;

  /// A new tile spawns after every [spawnEvery] moves.
  final int spawnEvery;
}

final class FitStateDetailsDto {
  const FitStateDetailsDto({required this.elapsedTime});

  final int elapsedTime;
}

final class SortStateDetailsDto {
  const SortStateDetailsDto({
    required this.goalsDone,
    required this.goalsTarget,
    required this.stackCapacity,
  });

  final int goalsDone;
  final int goalsTarget;

  /// The most chips a board stack holds.
  final int stackCapacity;
}

/// What the screen needs to draw the game after a start or a move.
final class GameSnapshotDto {
  GameSnapshotDto({
    required this.board,
    required this.score,
    required this.moves,
    required Iterable<PieceDto> visiblePieces,
    required this.variant,
    this.outcome = GameOutcome.playing,
    this.canUndo = false,
    this.canRedo = false,
  }) : visiblePieces = List.unmodifiable(visiblePieces);

  final BoardDto board;
  final int score;
  final int moves;
  final List<PieceDto> visiblePieces;
  final VariantStateDto<Object> variant;

  /// Whether the game continues, was won or was lost.
  final GameOutcome outcome;

  /// Whether the variant has a move to undo.
  final bool canUndo;

  /// Whether the variant has an undone move to redo.
  final bool canRedo;

  GameSnapshotDto withStatus({
    required GameOutcome outcome,
    required bool canUndo,
    required bool canRedo,
  }) => GameSnapshotDto(
    board: board,
    score: score,
    moves: moves,
    visiblePieces: visiblePieces,
    variant: variant,
    outcome: outcome,
    canUndo: canUndo,
    canRedo: canRedo,
  );
}

/// The result of an accepted move: the new state and what happened.
final class MoveResultDto {
  MoveResultDto({
    required this.snapshot,
    required Iterable<GameEventDto> events,
  }) : events = List.unmodifiable(events);

  final GameSnapshotDto snapshot;
  final List<GameEventDto> events;
}

/// The result of starting a game.
final class StartGameDto {
  const StartGameDto({
    required this.mode,
    required this.snapshot,
    this.levelId,
  });

  final HexaModes mode;
  final LevelID? levelId;
  final GameSnapshotDto snapshot;
}
