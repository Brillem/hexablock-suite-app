import '../../domain/progress/progress_entry.dart';

/// Represents a locally persisted progress entry awaiting remote synchronization.
final class PendingProgressEntry {
  const PendingProgressEntry({
    required this.gameId,
    required this.entryKey,
    required this.entry,
    required this.updatedAt,
  });

  final String gameId;
  final String entryKey;
  final ProgressEntry entry;
  final DateTime updatedAt;
}

/// Decoded remote progress entries belonging to a single [gameId].
final class RemoteGameProgressDto {
  RemoteGameProgressDto({
    required this.gameId,
    required Iterable<ProgressEntry> entries,
    this.updatedAt,
  }) : entries = List<ProgressEntry>.unmodifiable(entries);

  final String gameId;
  final List<ProgressEntry> entries;
  final DateTime? updatedAt;
}

/// Summary returned by [SyncProgressUseCase] after attempting push and pull sync.
final class SyncProgressResultDto {
  const SyncProgressResultDto({
    this.pushedCount = 0,
    this.pulledCount = 0,
    this.skippedBecauseOfflineOrGuest = false,
    this.errorMessage,
  });

  final int pushedCount;
  final int pulledCount;
  final bool skippedBecauseOfflineOrGuest;
  final String? errorMessage;

  bool get hasError => errorMessage != null;
}
