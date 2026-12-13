import '../../application/dtos/sync_progress_dtos.dart';
import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import '../../domain/progress/progress_entry.dart';

/// Translates progress entries and records between the client domain and the
/// backend REST contract defined in `openapi.yaml`.
///
/// Backend `gameId` mapping:
/// - `HexaModes.hexaLine` <-> `'lines'`
/// - `HexaModes.hexaFit` <-> `'fit'`
/// - `HexaModes.hexaSort` <-> `'sort'`
/// - `HexaModes.hexaMerge` <-> `'merge'`
final class ProgressApiMapper {
  const ProgressApiMapper();

  static String gameIdForMode(HexaModes mode) => switch (mode) {
    HexaModes.hexaLine => 'lines',
    HexaModes.hexaFit => 'fit',
    HexaModes.hexaSort => 'sort',
    HexaModes.hexaMerge => 'merge',
  };

  static HexaModes? modeForGameId(String gameId) => switch (gameId) {
    'lines' => HexaModes.hexaLine,
    'fit' => HexaModes.hexaFit,
    'sort' => HexaModes.hexaSort,
    'merge' => HexaModes.hexaMerge,
    _ => null,
  };

  /// Encodes `POST /progress/{gameId}/entries` request body (`SyncProgressRequestDto`).
  Map<String, Object?> toSyncRequestBody(List<ProgressEntry> entries) =>
      <String, Object?>{
        'entries': entries.map(toEntryJson).toList(growable: false),
      };

  /// Encodes a single [ProgressEntry] matching `ProgressEntryDto`.
  Map<String, Object?> toEntryJson(ProgressEntry entry) => switch (entry) {
    ScoreEntry(:final points, :final bestTile) => <String, Object?>{
      'type': 'score',
      'points': points,
      'bestTile': ?bestTile,
    },
    LevelRated(:final levelId, :final stars) => <String, Object?>{
      'type': 'levelRated',
      'levelId': levelId.id,
      'stars': stars,
    },
    LevelCompleted(:final levelId, :final moves) => <String, Object?>{
      'type': 'levelCompleted',
      'levelId': levelId.id,
      'moves': moves,
    },
  };

  /// Decodes the JSON array returned by `GET /progress`.
  List<RemoteGameProgressDto> fromRecordListJson(Object? body) {
    if (body is! List<Object?>) {
      throw const FormatException('Expected a JSON array of progress records.');
    }
    return body.map(fromRecordJson).toList(growable: false);
  }

  /// Decodes a single `ProgressRecordDto` returned by `GET /progress/{gameId}`
  /// or `POST /progress/{gameId}/entries`.
  RemoteGameProgressDto fromRecordJson(Object? body) {
    if (body is! Map<String, Object?>) {
      throw const FormatException(
        'Expected a JSON object for progress record.',
      );
    }

    final gameId = body['gameId'];
    if (gameId is! String || gameId.trim().isEmpty) {
      throw const FormatException('Progress record is missing a valid gameId.');
    }

    if (body.containsKey('bestScore')) {
      final bestScore = body['bestScore'];
      final achievedAt = _parseDateTime(body['achievedAt']);
      if (bestScore == null) {
        return RemoteGameProgressDto(
          gameId: gameId,
          entries: const <ProgressEntry>[],
          updatedAt: achievedAt,
        );
      }
      if (bestScore is! num) {
        throw const FormatException('Score record has invalid bestScore.');
      }
      // Only `MergeRecord` has `bestTile`; older backends omit it.
      final bestTile = body['bestTile'];
      if (bestTile != null && bestTile is! num) {
        throw const FormatException('Merge record has invalid bestTile.');
      }
      return RemoteGameProgressDto(
        gameId: gameId,
        entries: <ProgressEntry>[
          ScoreEntry(
            points: bestScore.toInt(),
            bestTile: (bestTile as num?)?.toInt(),
          ),
        ],
        updatedAt: achievedAt,
      );
    }

    final rawLevels = body['levels'];
    if (rawLevels is List<Object?>) {
      final mode = modeForGameId(gameId);
      final entries = <ProgressEntry>[];
      DateTime? latestAchievedAt;

      for (final rawLevel in rawLevels) {
        if (rawLevel is! Map<String, Object?>) {
          throw const FormatException('Level progress item must be an object.');
        }
        final levelNum = rawLevel['levelId'];
        if (levelNum is! num) {
          throw const FormatException('Level progress item missing levelId.');
        }
        final achievedAt = _parseDateTime(rawLevel['achievedAt']);
        if (achievedAt != null &&
            (latestAchievedAt == null ||
                achievedAt.isAfter(latestAchievedAt))) {
          latestAchievedAt = achievedAt;
        }

        final stars = rawLevel['stars'];
        final bestMoves = rawLevel['bestMoves'];
        if (stars is num) {
          entries.add(
            LevelRated(
              levelId: LevelID(mode ?? HexaModes.hexaFit, levelNum.toInt()),
              stars: stars.toInt(),
            ),
          );
        } else if (bestMoves is num) {
          entries.add(
            LevelCompleted(
              levelId: LevelID(mode ?? HexaModes.hexaSort, levelNum.toInt()),
              moves: bestMoves.toInt(),
            ),
          );
        }
      }

      return RemoteGameProgressDto(
        gameId: gameId,
        entries: entries,
        updatedAt: latestAchievedAt,
      );
    }

    throw FormatException('Unsupported progress record format for "$gameId".');
  }

  static DateTime? _parseDateTime(Object? raw) {
    if (raw is String && raw.trim().isNotEmpty) {
      return DateTime.tryParse(raw)?.toUtc();
    }
    return null;
  }
}
