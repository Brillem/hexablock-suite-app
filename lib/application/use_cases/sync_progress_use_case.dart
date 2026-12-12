import '../dtos/command_dtos.dart';
import '../dtos/sync_progress_dtos.dart';
import '../ports/i_command_handler.dart';
import '../ports/remote_gateway_exception.dart';
import '../ports/i_local_progress_store.dart';
import '../ports/i_progress_remote_gateway.dart';
import '../ports/i_token_storage.dart';

/// Synchronizes local pending progress entries with the backend and merges
/// remote records back into local storage without losing better local records.
final class SyncProgressUseCase
    implements ICommandHandler<EmptyCommand, SyncProgressResultDto> {
  const SyncProgressUseCase({
    required this._localStore,
    required this._remoteGateway,
    required this._tokenStorage,
  });

  static const int _maxEntriesPerBatch = 100;

  final ILocalProgressStore _localStore;
  final IProgressRemoteGateway _remoteGateway;
  final ITokenStorage _tokenStorage;

  @override
  Future<SyncProgressResultDto> execute([
    EmptyCommand command = const EmptyCommand(),
  ]) async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.trim().isEmpty) {
      return const SyncProgressResultDto(skippedBecauseOfflineOrGuest: true);
    }

    var pushedCount = 0;
    var pulledCount = 0;

    try {
      final pendingEntries = await _localStore.listPending();
      final groupedByGame = <String, List<PendingProgressEntry>>{};
      for (final item in pendingEntries) {
        groupedByGame
            .putIfAbsent(item.gameId, () => <PendingProgressEntry>[])
            .add(item);
      }

      for (final entry in groupedByGame.entries) {
        final gameId = entry.key;
        final items = entry.value;
        for (
          var offset = 0;
          offset < items.length;
          offset += _maxEntriesPerBatch
        ) {
          final end = (offset + _maxEntriesPerBatch < items.length)
              ? offset + _maxEntriesPerBatch
              : items.length;
          final batch = items.sublist(offset, end);

          await _remoteGateway.pushEntries(
            gameId,
            batch.map((item) => item.entry).toList(growable: false),
          );
          await _localStore.markSynced(
            gameId: gameId,
            entryKeys: batch.map((item) => item.entryKey),
          );
          pushedCount += batch.length;
        }
      }

      final remoteRecords = await _remoteGateway.fetchAllProgress();
      for (final record in remoteRecords) {
        for (final remoteEntry in record.entries) {
          await _localStore.mergeRemoteEntry(
            gameId: record.gameId,
            entry: remoteEntry,
            updatedAt: record.updatedAt,
          );
          pulledCount++;
        }
      }

      return SyncProgressResultDto(
        pushedCount: pushedCount,
        pulledCount: pulledCount,
      );
    } on RemoteGatewayException catch (exception) {
      return SyncProgressResultDto(
        pushedCount: pushedCount,
        pulledCount: pulledCount,
        skippedBecauseOfflineOrGuest: exception.isConnectivityError,
        errorMessage: exception.message,
      );
    } catch (error) {
      return SyncProgressResultDto(
        pushedCount: pushedCount,
        pulledCount: pulledCount,
        errorMessage: error.toString(),
      );
    }
  }
}
