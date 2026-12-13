import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import '../../domain/variants/merge/merge_config.dart';

/// How a mode starts: free play or a designed level.
enum GameStartKind { run, level }

final class StartRunCommand<TDetails> {
  const StartRunCommand({required this.mode, required this.options});

  final HexaModes mode;
  final TDetails options;
}

final class StartLevelCommand {
  const StartLevelCommand({required this.levelId});

  final LevelID levelId;
}

/// The data a registered game module receives to start.
final class StartGameInput<TDetails> {
  const StartGameInput({required this.mode, required this.details});

  final HexaModes mode;
  final TDetails details;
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

final class LinesOptionsDto {
  const LinesOptionsDto({required this.seed});

  final int seed;
}

final class MergeOptionsDto {
  const MergeOptionsDto({
    required this.seed,
    this.targetValue = MergeConfig.defaultTargetValue,
  });

  final int seed;

  /// The goal tile; reaching it is announced once and the run goes on.
  final int targetValue;
}

/// Lines and Sort: place a tray piece with its pivot on [anchor].
final class PlacePieceDto {
  const PlacePieceDto({required this.pieceId, required this.anchor});

  final int pieceId;
  final String anchor;
}

/// Merge: slide the tile at [origin] toward [direction] (a cell key offset).
final class SlideTileDto {
  const SlideTileDto({required this.origin, required this.direction});

  final String origin;
  final String direction;
}

/// Fit: place a piece, rotated [rotationSteps] times, at [anchor].
final class PlaceFitPieceDto {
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
final class RemoveFitPieceDto {
  const RemoveFitPieceDto({required this.pieceId});

  final int pieceId;
}

/// Fit: shift a placed piece by [offset] (a cell key delta), as one move.
final class MoveFitPieceDto {
  const MoveFitPieceDto({required this.pieceId, required this.offset});

  final int pieceId;
  final String offset;
}
