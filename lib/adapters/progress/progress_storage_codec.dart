import 'dart:convert';

import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import '../../domain/progress/progress_entry.dart';

/// Polymorphic codec and deterministic non-regressive comparison helpers for
/// storing domain [ProgressEntry] variants in the local SQLite `local_progress` table.
final class ProgressStorageCodec {
  const ProgressStorageCodec();

  static const String scoreEntryKey = 'score';

  /// Returns a deterministic `entry_key` unique within a `game_id`.
  String entryKeyFor(ProgressEntry entry) => switch (entry) {
    ScoreEntry() => scoreEntryKey,
    LevelRated(:final levelId) => 'level:${levelId.id}',
    LevelCompleted(:final levelId) => 'level:${levelId.id}',
  };

  /// Serializes [entry] to JSON suitable for `local_progress.payload_json`.
  String encode(ProgressEntry entry) => jsonEncode(switch (entry) {
    ScoreEntry(:final points) => <String, Object?>{
      'type': 'score',
      'points': points,
    },
    LevelRated(:final levelId, :final stars) => <String, Object?>{
      'type': 'levelRated',
      'mode': levelId.mode.name,
      'levelId': levelId.id,
      'stars': stars,
    },
    LevelCompleted(:final levelId, :final moves) => <String, Object?>{
      'type': 'levelCompleted',
      'mode': levelId.mode.name,
      'levelId': levelId.id,
      'moves': moves,
    },
  });

  /// Deserializes [payloadJson] back into its concrete [ProgressEntry] subtype.
  ProgressEntry decode(String payloadJson) {
    final raw = jsonDecode(payloadJson);
    if (raw is! Map<String, Object?>) {
      throw const FormatException(
        'Stored progress payload must be a JSON object.',
      );
    }

    return switch (raw['type']) {
      'score' => ScoreEntry(points: _requireInt(raw, 'points')),
      'levelRated' => LevelRated(
        levelId: LevelID(
          _decodeMode(raw['mode'], fallback: HexaModes.hexaFit),
          _requireInt(raw, 'levelId'),
        ),
        stars: _requireInt(raw, 'stars'),
      ),
      'levelCompleted' => LevelCompleted(
        levelId: LevelID(
          _decodeMode(raw['mode'], fallback: HexaModes.hexaSort),
          _requireInt(raw, 'levelId'),
        ),
        moves: _requireInt(raw, 'moves'),
      ),
      final unknown => throw FormatException(
        'Unsupported stored progress entry type: $unknown',
      ),
    };
  }

  /// Compares [existing] against [incoming] for the same `(game_id, entry_key)`.
  ///
  /// Returns:
  /// - `-1` when [incoming] is strictly better than [existing]
  /// - `0` when both represent the same best value
  /// - `1` when [existing] is strictly better than [incoming]
  int compareExistingToIncoming(
    ProgressEntry existing,
    ProgressEntry incoming,
  ) => switch ((existing, incoming)) {
    (ScoreEntry(points: final a), ScoreEntry(points: final b)) =>
      a > b ? 1 : (a < b ? -1 : 0),
    (LevelRated(stars: final a), LevelRated(stars: final b)) =>
      a > b ? 1 : (a < b ? -1 : 0),
    (LevelCompleted(moves: final a), LevelCompleted(moves: final b)) =>
      a < b ? 1 : (a > b ? -1 : 0),
    _ => -1,
  };

  static int _requireInt(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is num) return value.toInt();
    throw FormatException('Missing or invalid integer field "$key".');
  }

  static HexaModes _decodeMode(Object? raw, {required HexaModes fallback}) {
    if (raw is String) {
      for (final mode in HexaModes.values) {
        if (mode.name == raw) return mode;
      }
    }
    return fallback;
  }
}
