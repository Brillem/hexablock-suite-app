import '../../application/ports/i_local_progress_store.dart';
import '../../application/ports/i_progress_repository.dart';
import '../../application/ports/i_progress_remote_gateway.dart';
import '../../application/ports/i_token_storage.dart';
import '../../domain/game/hexa_modes.dart';
import '../../domain/progress/progress_entry.dart';
import 'progress_api_mapper.dart';

/// Local-First + Store-and-Forward implementation of [IProgressRepository].
///
/// - [load] always reads from [ILocalProgressStore] (fast and 100% offline).
/// - [save] writes locally first as `'pending'`, then attempts an immediate
///   best-effort push when an authentication token is present; network or server
///   errors are swallowed safely so gameplay never fails and the entry remains
///   `'pending'` for the next [SyncProgressUseCase] run.
final class HybridProgressRepository implements IProgressRepository {
  const HybridProgressRepository({
    required this._localStore,
    required this._remoteGateway,
    required this._tokenStorage,
    this._clock,
  });

  final ILocalProgressStore _localStore;
  final IProgressRemoteGateway _remoteGateway;
  final ITokenStorage _tokenStorage;
  final DateTime Function()? _clock;

  @override
  Future<ProgressInfo> load(String playerId, HexaModes mode) async {
    final gameId = ProgressApiMapper.gameIdForMode(mode);
    final entries = await _localStore.readAllForGame(gameId);
    return ProgressInfo(entries: entries);
  }

  @override
  Future<void> save(
    String playerId,
    HexaModes mode,
    ProgressEntry entry,
  ) async {
    final gameId = ProgressApiMapper.gameIdForMode(mode);
    final stored = await _localStore.upsertLocalPending(
      gameId: gameId,
      entry: entry,
      updatedAt: _clock?.call(),
    );

    final token = await _tokenStorage.readToken();
    if (token == null || token.trim().isEmpty) {
      return;
    }

    try {
      await _remoteGateway.pushEntries(gameId, <ProgressEntry>[stored.entry]);
      await _localStore.markSynced(
        gameId: gameId,
        entryKeys: <String>[stored.entryKey],
      );
    } catch (_) {
      // Store-and-forward: keep local entry pending for the next explicit sync.
    }
  }
}
