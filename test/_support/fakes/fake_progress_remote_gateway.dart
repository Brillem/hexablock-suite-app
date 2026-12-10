import 'package:hexablock_suite/application/dtos/sync_progress_dtos.dart';
import 'package:hexablock_suite/application/ports/i_progress_remote_gateway.dart';
import 'package:hexablock_suite/domain/progress/progress_entry.dart';

/// Recorded call made to [FakeProgressRemoteGateway.pushEntries].
final class PushedProgressBatch {
  const PushedProgressBatch({required this.gameId, required this.entries});

  final String gameId;
  final List<ProgressEntry> entries;
}

/// Deterministic in-memory [IProgressRemoteGateway] fake for sync and hybrid tests.
final class FakeProgressRemoteGateway implements IProgressRemoteGateway {
  final List<PushedProgressBatch> pushedBatches = <PushedProgressBatch>[];
  List<RemoteGameProgressDto> _remoteRecords = <RemoteGameProgressDto>[];
  Object? _pushError;
  Object? _fetchError;
  int fetchAllCallCount = 0;

  void stubRemoteRecords(List<RemoteGameProgressDto> records) {
    _remoteRecords = List<RemoteGameProgressDto>.of(records);
  }

  void failPushWith(Object error) {
    _pushError = error;
  }

  void failFetchWith(Object error) {
    _fetchError = error;
  }

  @override
  Future<List<RemoteGameProgressDto>> fetchAllProgress() async {
    fetchAllCallCount++;
    if (_fetchError != null) {
      throw _fetchError!;
    }
    return List<RemoteGameProgressDto>.unmodifiable(_remoteRecords);
  }

  @override
  Future<RemoteGameProgressDto> fetchGameProgress(String gameId) async {
    if (_fetchError != null) {
      throw _fetchError!;
    }
    for (final record in _remoteRecords) {
      if (record.gameId == gameId) return record;
    }
    return RemoteGameProgressDto(
      gameId: gameId,
      entries: const <ProgressEntry>[],
    );
  }

  @override
  Future<RemoteGameProgressDto> pushEntries(
    String gameId,
    List<ProgressEntry> entries,
  ) async {
    if (_pushError != null) {
      throw _pushError!;
    }
    pushedBatches.add(
      PushedProgressBatch(
        gameId: gameId,
        entries: List<ProgressEntry>.unmodifiable(entries),
      ),
    );
    return RemoteGameProgressDto(gameId: gameId, entries: entries);
  }
}
