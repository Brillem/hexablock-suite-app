import '../../application/dtos/level_dtos.dart';
import '../../application/ports/i_level_repository.dart';
import '../../application/ports/i_local_level_cache.dart';
import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import 'json_level_repository.dart';
import 'level_json.dart';

/// Offline-first [ILevelRepository] composing a bundled asset fallback
/// ([JsonLevelRepository]) with a persistent [ILocalLevelCache].
///
/// Cached records override bundled levels with the same `levelId` and append
/// newly downloaded levels, always returned in ascending `order`.
final class OfflineFirstLevelRepository implements ILevelRepository {
  const OfflineFirstLevelRepository({
    required this._fallback,
    required this._cache,
    LevelDto<Object> Function(LevelID, String)? parser,
  }) : _parser = parser ?? JsonLevelRepository.parseLevelJson;

  final ILevelRepository _fallback;
  final ILocalLevelCache _cache;
  final LevelDto<Object> Function(LevelID, String) _parser;

  @override
  Future<LevelDto<Object>> load(LevelID levelId) async {
    final gameId = LevelJson.gameIdOf(levelId.getMode());
    final cached = await _cache.readLevel(gameId, '${levelId.id}');
    if (cached != null) {
      return _parser(levelId, cached.payloadJson);
    }
    return _fallback.load(levelId);
  }

  @override
  Future<List<LevelID>> listLevels(HexaModes mode) async {
    final gameId = LevelJson.gameIdOf(mode);
    final fallbackIds = await _fallback.listLevels(mode);
    final cachedRecords = await _cache.readLevels(gameId);

    if (cachedRecords.isEmpty) {
      return fallbackIds;
    }

    final mergedOrderByLevelId = <int, int>{};
    for (var index = 0; index < fallbackIds.length; index++) {
      mergedOrderByLevelId[fallbackIds[index].id] = index + 1;
    }

    for (final record in cachedRecords) {
      final parsedId = int.tryParse(record.levelId);
      if (parsedId != null) {
        mergedOrderByLevelId[parsedId] = record.order;
      }
    }

    final sortedEntries = mergedOrderByLevelId.entries.toList()
      ..sort((a, b) {
        final orderComparison = a.value.compareTo(b.value);
        return orderComparison != 0 ? orderComparison : a.key.compareTo(b.key);
      });

    return sortedEntries
        .map((entry) => LevelID(mode, entry.key))
        .toList(growable: false);
  }
}
