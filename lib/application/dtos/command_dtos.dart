import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';

/// Shared input for commands that need no parameters.
final class EmptyCommand {
  const EmptyCommand();
}

enum GameStartKind { run, level }

abstract interface class StartGameInput {
  HexaModes get mode;
}

sealed class StartRunCommand implements StartGameInput {
  const StartRunCommand();
}

final class StartLevelCommand {
  const StartLevelCommand({required this.levelId});

  final LevelID levelId;
}

final class ApplyMoveCommand<TMoveDetails> {
  const ApplyMoveCommand({required this.details});

  final TMoveDetails details;
}

final class UndoMoveCommand {
  const UndoMoveCommand();
}

final class RedoMoveCommand {
  const RedoMoveCommand();
}

final class LinesOptionsDto extends StartRunCommand {
  @override
  HexaModes get mode => HexaModes.hexaLine;

  const LinesOptionsDto({required this.seed});

  final int seed;
}

final class MergeOptionsDto extends StartRunCommand {
  @override
  HexaModes get mode => HexaModes.hexaMerge;

  const MergeOptionsDto({required this.seed, required this.targetValue});

  final int seed;
  final int targetValue;
}

/// Lines and Sort: place a tray piece with its pivot on [anchor].
sealed class MoveDetailsDto {
  const MoveDetailsDto();
}

final class PlacePieceDto extends MoveDetailsDto {
  const PlacePieceDto({required this.pieceId, required this.anchor});

  final int pieceId;
  final String anchor;
}

/// Merge: slide the tile at [origin] toward [direction] (a cell key offset).
final class SlideTileDto extends MoveDetailsDto {
  const SlideTileDto({required this.origin, required this.direction});

  final String origin;
  final String direction;
}

/// Fit: place a piece, rotated [rotationSteps] times, at [anchor].
final class PlaceFitPieceDto extends MoveDetailsDto {
  const PlaceFitPieceDto({
    required this.pieceId,
    required this.anchor,
    required this.rotationSteps,
  });

  final int pieceId;
  final String anchor;
  final int rotationSteps;
}

/// Fit: take a placed piece off the board.
final class RemoveFitPieceDto extends MoveDetailsDto {
  const RemoveFitPieceDto({required this.pieceId});

  final int pieceId;
}

/// Fit: shift a placed piece by [offset] (a cell key delta), as one move.
final class MoveFitPieceDto extends MoveDetailsDto {
  const MoveFitPieceDto({required this.pieceId, required this.offset});

  final int pieceId;
  final String offset;
}
