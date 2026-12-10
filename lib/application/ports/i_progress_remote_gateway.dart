import '../../domain/progress/progress_entry.dart';
import '../dtos/sync_progress_dtos.dart';

/// Remote API gateway for fetching and synchronizing player progress records.
abstract interface class IProgressRemoteGateway {
  /// Fetches all progress records for the authenticated player (`GET /progress`).
  Future<List<RemoteGameProgressDto>> fetchAllProgress();

  /// Fetches the progress record for a single [gameId] (`GET /progress/{gameId}`).
  Future<RemoteGameProgressDto> fetchGameProgress(String gameId);

  /// Uploads one or more [entries] for [gameId] (`POST /progress/{gameId}/entries`)
  /// and returns the server's merged progress record.
  Future<RemoteGameProgressDto> pushEntries(
    String gameId,
    List<ProgressEntry> entries,
  );
}
