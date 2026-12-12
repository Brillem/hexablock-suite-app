import 'dart:convert';

import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/saved_game_dtos.dart';
import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';

/// JSON codec for [SavedGameDto], tagging every polymorphic part by type.
///
/// Throws [FormatException] for a payload it cannot read and
/// [ArgumentError] for start options or move details it does not know.
final class SavedGameCodec {
  const SavedGameCodec();

  String encode(SavedGameDto game) => jsonEncode(<String, Object?>{
    'mode': game.mode.name,
    'start': _encodeStart(game.start),
    'steps': [for (final step in game.steps) _encodeStep(step)],
    'elapsedSeconds': game.elapsedSeconds,
  });

  SavedGameDto decode(String payloadJson) {
    final raw = _object(jsonDecode(payloadJson), 'saved game');
    final steps = raw['steps'];
    if (steps is! List<Object?>) {
      throw const FormatException('Saved game steps must be a list.');
    }
    return SavedGameDto(
      mode: _mode(raw['mode']),
      start: _decodeStart(_object(raw['start'], 'start')),
      steps: [for (final step in steps) _decodeStep(_object(step, 'step'))],
      elapsedSeconds: _int(raw, 'elapsedSeconds'),
    );
  }

  Map<String, Object?> _encodeStart(SavedGameStart start) => switch (start) {
    SavedRunStart(:final options) => <String, Object?>{
      'type': 'run',
      'options': _encodeOptions(options),
    },
    SavedLevelStart(:final levelId) => <String, Object?>{
      'type': 'level',
      'mode': levelId.mode.name,
      'levelId': levelId.id,
    },
  };

  SavedGameStart _decodeStart(Map<String, Object?> raw) =>
      switch (raw['type']) {
        'run' => SavedRunStart(
          options: _decodeOptions(_object(raw['options'], 'options')),
        ),
        'level' => SavedLevelStart(
          levelId: LevelID(_mode(raw['mode']), _int(raw, 'levelId')),
        ),
        final other => throw FormatException('Unknown saved start: $other'),
      };

  Map<String, Object?> _encodeOptions(Object options) => switch (options) {
    LinesOptionsDto(:final seed) => <String, Object?>{
      'type': 'lines',
      'seed': seed,
    },
    MergeOptionsDto(:final seed, :final targetValue) => <String, Object?>{
      'type': 'merge',
      'seed': seed,
      'targetValue': targetValue,
    },
    _ => throw ArgumentError.value(options, 'options', 'Cannot be saved'),
  };

  StartRunCommand _decodeOptions(Map<String, Object?> raw) =>
      switch (raw['type']) {
        'lines' => LinesOptionsDto(seed: _int(raw, 'seed')),
        'merge' => MergeOptionsDto(
          seed: _int(raw, 'seed'),
          targetValue: _int(raw, 'targetValue'),
        ),
        final other => throw FormatException('Unknown saved options: $other'),
      };

  Map<String, Object?> _encodeStep(SavedGameStep step) => switch (step) {
    AppliedMoveStep(:final details) => <String, Object?>{
      'type': 'move',
      'details': _encodeMove(details),
    },
    UndoneStep() => const <String, Object?>{'type': 'undo'},
    RedoneStep() => const <String, Object?>{'type': 'redo'},
  };

  SavedGameStep _decodeStep(Map<String, Object?> raw) => switch (raw['type']) {
    'move' => AppliedMoveStep(
      details: _decodeMove(_object(raw['details'], 'details')),
    ),
    'undo' => const UndoneStep(),
    'redo' => const RedoneStep(),
    final other => throw FormatException('Unknown saved step: $other'),
  };

  Map<String, Object?> _encodeMove(Object details) => switch (details) {
    PlacePieceDto(:final pieceId, :final anchor) => <String, Object?>{
      'type': 'placePiece',
      'pieceId': pieceId,
      'anchor': anchor,
    },
    SlideTileDto(:final origin, :final direction) => <String, Object?>{
      'type': 'slideTile',
      'origin': origin,
      'direction': direction,
    },
    PlaceFitPieceDto(:final pieceId, :final anchor, :final rotationSteps) =>
      <String, Object?>{
        'type': 'placeFitPiece',
        'pieceId': pieceId,
        'anchor': anchor,
        'rotationSteps': rotationSteps,
      },
    RemoveFitPieceDto(:final pieceId) => <String, Object?>{
      'type': 'removeFitPiece',
      'pieceId': pieceId,
    },
    MoveFitPieceDto(:final pieceId, :final offset) => <String, Object?>{
      'type': 'moveFitPiece',
      'pieceId': pieceId,
      'offset': offset,
    },
    _ => throw ArgumentError.value(details, 'details', 'Cannot be saved'),
  };

  MoveDetailsDto _decodeMove(Map<String, Object?> raw) => switch (raw['type']) {
    'placePiece' => PlacePieceDto(
      pieceId: _int(raw, 'pieceId'),
      anchor: _string(raw, 'anchor'),
    ),
    'slideTile' => SlideTileDto(
      origin: _string(raw, 'origin'),
      direction: _string(raw, 'direction'),
    ),
    'placeFitPiece' => PlaceFitPieceDto(
      pieceId: _int(raw, 'pieceId'),
      anchor: _string(raw, 'anchor'),
      rotationSteps: _int(raw, 'rotationSteps'),
    ),
    'removeFitPiece' => RemoveFitPieceDto(pieceId: _int(raw, 'pieceId')),
    'moveFitPiece' => MoveFitPieceDto(
      pieceId: _int(raw, 'pieceId'),
      offset: _string(raw, 'offset'),
    ),
    final other => throw FormatException('Unknown saved move: $other'),
  };

  static Map<String, Object?> _object(Object? value, String what) {
    if (value is Map<String, Object?>) return value;
    throw FormatException('Saved $what must be a JSON object.');
  }

  static HexaModes _mode(Object? name) => HexaModes.values.firstWhere(
    (mode) => mode.name == name,
    orElse: () => throw FormatException('Unknown saved mode: $name'),
  );

  static int _int(Map<String, Object?> raw, String key) {
    final value = raw[key];
    if (value is int) return value;
    throw FormatException('Saved "$key" must be an integer.');
  }

  static String _string(Map<String, Object?> raw, String key) {
    final value = raw[key];
    if (value is String) return value;
    throw FormatException('Saved "$key" must be a string.');
  }
}
