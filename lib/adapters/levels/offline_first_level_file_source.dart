import 'dart:convert';

import '../../application/ports/i_local_level_cache.dart';
import '../../domain/game/level_id.dart';
import 'i_level_file_source.dart';
import 'level_json.dart';

/// Resolves raw level files from the synchronized cache and bundled assets.
final class OfflineFirstLevelFileSource implements ILevelFileSource {
  const OfflineFirstLevelFileSource({
    required this._fallback,
    required this._cache,
  });

  final ILevelFileSource _fallback;
  final ILocalLevelCache _cache;

  @override
  Future<String> read(LevelID levelId) async {
    final gameId = LevelJson.gameIdOf(levelId.getMode());
    final record = await _cache.readLevel(gameId, '${levelId.id}');
    if (record != null) return record.payloadJson;
    return _fallback.read(levelId);
  }

  @override
  Future<String> readIndex() async {
    final index =
        jsonDecode(await _fallback.readIndex()) as Map<String, Object?>;
    for (final gameId in LevelJson.gameIds) {
      final records = await _cache.readLevels(gameId);
      if (records.isEmpty) continue;
      final bundledIds = (index[gameId] as List<Object?>? ?? const [])
          .cast<int>();
      final orderById = <int, int>{
        for (final (index, id) in bundledIds.indexed) id: index + 1,
      };
      for (final record in records) {
        final id = int.tryParse(record.levelId);
        if (id != null) orderById[id] = record.order;
      }
      final ordered = orderById.entries.toList()
        ..sort((a, b) {
          final byOrder = a.value.compareTo(b.value);
          return byOrder != 0 ? byOrder : a.key.compareTo(b.key);
        });
      index[gameId] = [for (final entry in ordered) entry.key];
    }
    return jsonEncode(index);
  }
}
