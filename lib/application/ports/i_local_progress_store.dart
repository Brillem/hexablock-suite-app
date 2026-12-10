import '../../domain/progress/progress_entry.dart';
import '../dtos/sync_progress_dtos.dart';

/// Local persistence port supporting offline-first reads, pending queues,
/// and non-regressive merges keyed by an open [gameId].
abstract interface class ILocalProgressStore {
  /// Returns all stored entries for [gameId].
  Future<List<ProgressEntry>> readAllForGame(String gameId);

  /// Persists [entry] locally applying best-record merge rules and marks
  /// new or improved entries as `'pending'`.
  ///
  /// Returns the resulting stored entry snapshot (with its deterministic `entryKey`).
  Future<PendingProgressEntry> upsertLocalPending({
    required String gameId,
    required ProgressEntry entry,
    DateTime? updatedAt,
  });

  /// Lists all entries across every [gameId] currently marked `'pending'`.
  Future<List<PendingProgressEntry>> listPending();

  /// Marks the specified [entryKeys] under [gameId] as `'synced'`.
  Future<void> markSynced({
    required String gameId,
    required Iterable<String> entryKeys,
  });

  /// Merges a remote [entry] into local storage without ever downgrading a
  /// strictly better local record.
  Future<void> mergeRemoteEntry({
    required String gameId,
    required ProgressEntry entry,
    DateTime? updatedAt,
  });
}
