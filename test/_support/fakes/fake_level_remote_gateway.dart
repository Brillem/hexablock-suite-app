import 'package:hexablock_suite/application/dtos/level_sync_dtos.dart';
import 'package:hexablock_suite/application/ports/i_level_remote_gateway.dart';

/// Recorded invocation of [FakeLevelRemoteGateway.fetchLevels].
final class LevelFetchCall {
  const LevelFetchCall({required this.gameId, this.updatedSince});

  final String gameId;
  final DateTime? updatedSince;
}

/// Deterministic in-memory [ILevelRemoteGateway] fake for sync tests.
final class FakeLevelRemoteGateway implements ILevelRemoteGateway {
  final List<LevelFetchCall> fetchCalls = <LevelFetchCall>[];
  List<CachedLevelRecord> _nextLevels = const <CachedLevelRecord>[];
  Object? _nextError;

  void stubLevels(List<CachedLevelRecord> levels) {
    _nextLevels = List<CachedLevelRecord>.unmodifiable(levels);
    _nextError = null;
  }

  void failWith(Object error) {
    _nextError = error;
  }

  @override
  Future<List<CachedLevelRecord>> fetchLevels(
    String gameId, {
    DateTime? updatedSince,
  }) async {
    fetchCalls.add(LevelFetchCall(gameId: gameId, updatedSince: updatedSince));
    if (_nextError != null) {
      throw _nextError!;
    }
    return _nextLevels;
  }

  @override
  Future<CachedLevelRecord> fetchLevel(String gameId, String levelId) async {
    if (_nextError != null) {
      throw _nextError!;
    }
    return _nextLevels.firstWhere(
      (level) => level.gameId == gameId && level.levelId == levelId,
    );
  }
}
