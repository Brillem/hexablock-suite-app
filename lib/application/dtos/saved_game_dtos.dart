import 'command_dtos.dart';
import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import 'snapshot_dtos.dart';

/// How a saved game started, enough to start it again identically.
sealed class SavedGameStart {
  const SavedGameStart();
}

/// Free play (Lines and Merge) with the options the player chose, seed included.
final class SavedRunStart extends SavedGameStart {
  const SavedRunStart({required this.options});

  final StartRunCommand options;
}

/// A designed level (Fit and Sort).
final class SavedLevelStart extends SavedGameStart {
  const SavedLevelStart({required this.levelId});

  final LevelID levelId;
}

/// One accepted command of a game, in the order the player gave them.
sealed class SavedGameStep {
  const SavedGameStep();
}

/// A move, with the same details the screen sent.
final class AppliedMoveStep extends SavedGameStep {
  const AppliedMoveStep({required this.details});

  final MoveDetailsDto details;
}

final class UndoneStep extends SavedGameStep {
  const UndoneStep();
}

final class RedoneStep extends SavedGameStep {
  const RedoneStep();
}

/// A game left in progress: its start, its journal of steps and the seconds
/// its attempt clock showed when it was last saved.
final class SavedGameDto {
  const SavedGameDto({
    required this.mode,
    required this.start,
    required this.steps,
    required this.elapsedSeconds,
  });

  final HexaModes mode;
  final SavedGameStart start;
  final List<SavedGameStep> steps;
  final int elapsedSeconds;
}

/// A game restored from its save, ready to continue.
final class ResumedGameDto {
  const ResumedGameDto({
    required this.game,
    required this.initialSnapshot,
    required this.elapsedSeconds,
  });

  final StartGameDto game;
  final GameSnapshotDto initialSnapshot;

  /// The seconds the attempt clock continues from (used by Fit).
  final int elapsedSeconds;
}
