import '../../domain/game/hexa_modes.dart';
import '../dtos/level_sync_dtos.dart';
import '../levels/level_game_ids.dart';
import '../ports/i_command_handler.dart';
import '../ports/remote_gateway_exception.dart';
import '../ports/i_level_remote_gateway.dart';
import '../ports/i_local_level_cache.dart';

/// Incrementally synchronizes level definitions for a given [gameId] from the
/// backend into [ILocalLevelCache] without breaking offline play.
final class SyncLevelsUseCase
    implements ICommandHandler<String, SyncLevelsResultDto> {
  const SyncLevelsUseCase({required this._cache, required this._remoteGateway});

  final ILocalLevelCache _cache;
  final ILevelRemoteGateway _remoteGateway;

  /// Synchronizes the levels of a level-based [mode].
  Future<SyncLevelsResultDto> executeForMode(HexaModes mode) =>
      execute(LevelGameIds.of(mode));

  @override
  Future<SyncLevelsResultDto> execute(String gameId) async {
    try {
      final latestUpdatedAt = await _cache.getLatestUpdatedAt(gameId);
      final fetched = await _remoteGateway.fetchLevels(
        gameId,
        updatedSince: latestUpdatedAt,
      );
      if (fetched.isNotEmpty) {
        await _cache.upsertLevels(fetched);
      }
      return SyncLevelsResultDto(gameId: gameId, updatedCount: fetched.length);
    } on RemoteGatewayException catch (exception) {
      return SyncLevelsResultDto(
        gameId: gameId,
        skippedBecauseOffline: true,
        errorMessage: exception.message,
      );
    } catch (error) {
      return SyncLevelsResultDto(
        gameId: gameId,
        skippedBecauseOffline: true,
        errorMessage: error.toString(),
      );
    }
  }
}
