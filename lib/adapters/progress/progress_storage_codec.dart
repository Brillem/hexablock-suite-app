import 'dart:convert';
import 'dart:math' as math;

import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import '../../domain/progress/progress_entry.dart';

/// Polymorphic codec and deterministic non-regressive merge helpers for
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
    ScoreEntry(:final points, :final bestTile) => <String, Object?>{
      'type': 'score',
      'points': points,
      'bestTile': ?bestTile,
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
      // Payloads stored before best tiles existed have no 'bestTile'.
      'score' => ScoreEntry(
        points: _requireInt(raw, 'points'),
        bestTile: _optionalInt(raw, 'bestTile'),
      ),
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

  /// The best record of [existing] and [incoming] for the same
  /// `(game_id, entry_key)`, never worse than either.
  ///
  /// A score keeps the higher score and, on its own, the higher best tile,
  /// so a run that improves only one of them still counts. Stars keep the
  /// most and moves the fewest. Entries of different types keep [incoming].
  ProgressEntry bestOf(ProgressEntry existing, ProgressEntry incoming) =>
      switch ((existing, incoming)) {
        (final ScoreEntry a, final ScoreEntry b) => ScoreEntry(
          points: math.max(a.points, b.points),
          bestTile: _higher(a.bestTile, b.bestTile),
        ),
        (final LevelRated a, final LevelRated b) => b.stars > a.stars ? b : a,
        (final LevelCompleted a, final LevelCompleted b) =>
          b.moves < a.moves ? b : a,
        _ => incoming,
      };

  /// Whether [a] and [b] store the same values.
  bool sameRecord(ProgressEntry a, ProgressEntry b) => encode(a) == encode(b);

  static int? _higher(int? a, int? b) =>
      a == null ? b : (b == null ? a : math.max(a, b));

  static int? _optionalInt(Map<String, Object?> map, String key) =>
      map[key] == null ? null : _requireInt(map, key);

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
