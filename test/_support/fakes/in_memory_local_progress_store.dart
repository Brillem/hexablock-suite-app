import 'package:hexablock_suite/adapters/progress/progress_storage_codec.dart';
import 'package:hexablock_suite/application/dtos/sync_progress_dtos.dart';
import 'package:hexablock_suite/application/ports/i_local_progress_store.dart';
import 'package:hexablock_suite/domain/progress/progress_entry.dart';

final class _StoredRecord {
  _StoredRecord({
    required this.entry,
    required this.updatedAt,
    required this.isPending,
  });

  ProgressEntry entry;
  DateTime updatedAt;
  bool isPending;
}

/// Deterministic in-memory [ILocalProgressStore] fake applying the same
/// non-regressive merge rules as [SqliteProgressRepository].
final class InMemoryLocalProgressStore implements ILocalProgressStore {
  InMemoryLocalProgressStore({this._codec = const ProgressStorageCodec()});

  final ProgressStorageCodec _codec;
  final Map<String, Map<String, _StoredRecord>> _store =
      <String, Map<String, _StoredRecord>>{};

  bool isEntryPending(String gameId, String entryKey) =>
      _store[gameId]?[entryKey]?.isPending ?? false;

  @override
  Future<List<ProgressEntry>> readAllForGame(String gameId) async {
    final entries = _store[gameId];
    if (entries == null) return const <ProgressEntry>[];
    final sortedKeys = entries.keys.toList()..sort();
    return sortedKeys.map((key) => entries[key]!.entry).toList(growable: false);
  }

  @override
  Future<PendingProgressEntry> upsertLocalPending({
    required String gameId,
    required ProgressEntry entry,
    DateTime? updatedAt,
  }) async {
    final entryKey = _codec.entryKeyFor(entry);
    final timestamp = (updatedAt ?? DateTime.now()).toUtc();
    final bucket = _store.putIfAbsent(gameId, () => <String, _StoredRecord>{});
    final existing = bucket[entryKey];

    if (existing == null) {
      bucket[entryKey] = _StoredRecord(
        entry: entry,
        updatedAt: timestamp,
        isPending: true,
      );
      return PendingProgressEntry(
        gameId: gameId,
        entryKey: entryKey,
        entry: entry,
        updatedAt: timestamp,
      );
    }

    final comparison = _codec.compareExistingToIncoming(existing.entry, entry);
    if (comparison < 0) {
      existing
        ..entry = entry
        ..updatedAt = timestamp
        ..isPending = true;
    }

    return PendingProgressEntry(
      gameId: gameId,
      entryKey: entryKey,
      entry: existing.entry,
      updatedAt: existing.updatedAt,
    );
  }

  @override
  Future<List<PendingProgressEntry>> listPending() async {
    final pending = <PendingProgressEntry>[];
    final gameIds = _store.keys.toList()..sort();
    for (final gameId in gameIds) {
      final bucket = _store[gameId]!;
      final keys = bucket.keys.toList()..sort();
      for (final key in keys) {
        final record = bucket[key]!;
        if (record.isPending) {
          pending.add(
            PendingProgressEntry(
              gameId: gameId,
              entryKey: key,
              entry: record.entry,
              updatedAt: record.updatedAt,
            ),
          );
        }
      }
    }
    return pending;
  }

  @override
  Future<void> markSynced({
    required String gameId,
    required Iterable<String> entryKeys,
  }) async {
    final bucket = _store[gameId];
    if (bucket == null) return;
    for (final key in entryKeys) {
      final record = bucket[key];
      if (record != null) {
        record.isPending = false;
      }
    }
  }

  @override
  Future<void> mergeRemoteEntry({
    required String gameId,
    required ProgressEntry entry,
    DateTime? updatedAt,
  }) async {
    final entryKey = _codec.entryKeyFor(entry);
    final timestamp = (updatedAt ?? DateTime.now()).toUtc();
    final bucket = _store.putIfAbsent(gameId, () => <String, _StoredRecord>{});
    final existing = bucket[entryKey];

    if (existing == null) {
      bucket[entryKey] = _StoredRecord(
        entry: entry,
        updatedAt: timestamp,
        isPending: false,
      );
      return;
    }

    final comparison = _codec.compareExistingToIncoming(existing.entry, entry);
    if (comparison < 0) {
      existing
        ..entry = entry
        ..updatedAt = timestamp
        ..isPending = false;
    } else if (comparison == 0) {
      existing.isPending = false;
    } else {
      existing.isPending = true;
    }
  }
}
