import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'adapters/auth/http_auth_repository.dart';
import 'adapters/leaderboard/http_leaderboard_repository.dart';
import 'adapters/levels/http_level_remote_gateway.dart';
import 'adapters/levels/json_level_repository.dart';
import 'adapters/levels/offline_first_level_repository.dart';
import 'adapters/levels/sqlite_level_cache.dart';
import 'adapters/progress/http_progress_remote_gateway.dart';
import 'adapters/progress/hybrid_progress_repository.dart';
import 'adapters/progress/sqlite_progress_repository.dart';
import 'adapters/saved_games/sqlite_saved_game_store.dart';
import 'adapters/tutorials/sqlite_tutorial_store.dart';
import 'application/aspects/authenticated_command_authorization.dart';
import 'application/dtos/leaderboard_dtos.dart';
import 'application/use_cases/sync_levels_use_case.dart';
import 'application/use_cases/sync_progress_use_case.dart';
import 'infrastructure/asset_level_file_source.dart';
import 'infrastructure/hexa_suite_composition.dart';
import 'infrastructure/network/api_config.dart';
import 'infrastructure/network/http_api_client.dart';
import 'infrastructure/stopwatch_elapsed_time.dart';
import 'infrastructure/storage/local_database.dart';
import 'infrastructure/storage/secure_token_storage.dart';
import 'ui/hexa_suite_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final apiConfig = ApiConfig();
  const tokenStorage = SecureTokenStorage();
  final apiClient = HttpApiClient(
    config: apiConfig,
    tokenStorage: tokenStorage,
  );
  final authRepository = HttpAuthRepository(
    apiClient: apiClient,
    tokenStorage: tokenStorage,
  );

  // Browsers have no native SQLite: on the web the same database runs as
  // WebAssembly and the browser stores it in IndexedDB.
  final localDatabase = LocalDatabase(
    databaseFactory: kIsWeb ? databaseFactoryFfiWeb : null,
  );
  final localProgressStore = SqliteProgressRepository(
    localDatabase: localDatabase,
  );
  final remoteProgressGateway = HttpProgressRemoteGateway(apiClient: apiClient);
  final progressRepository = HybridProgressRepository(
    localStore: localProgressStore,
    remoteGateway: remoteProgressGateway,
    tokenStorage: tokenStorage,
  );
  final syncProgress = SyncProgressUseCase(
    localStore: localProgressStore,
    remoteGateway: remoteProgressGateway,
    tokenStorage: tokenStorage,
  );

  const assetLevelSource = AssetLevelFileSource();
  final localLevelCache = SqliteLevelCache(localDatabase: localDatabase);
  final remoteLevelGateway = HttpLevelRemoteGateway(apiClient: apiClient);
  final levelRepository = OfflineFirstLevelRepository(
    fallback: JsonLevelRepository(assetLevelSource),
    cache: localLevelCache,
  );
  final syncLevels = SyncLevelsUseCase(
    cache: localLevelCache,
    remoteGateway: remoteLevelGateway,
  );

  final leaderboardRepository = HttpLeaderboardRepository(apiClient: apiClient);
  final leaderboardAuthorization =
      AuthenticatedCommandAuthorization<GetLeaderboardCommand>(authRepository);

  final suite = HexaSuiteComposition(
    levelFiles: assetLevelSource,
    levelRepository: levelRepository,
    progress: progressRepository,
    auth: authRepository,
    tutorials: SqliteTutorialStore(localDatabase: localDatabase),
    savedGames: SqliteSavedGameStore(localDatabase: localDatabase),
    syncProgress: syncProgress,
    syncLevels: syncLevels,
    leaderboardRepository: leaderboardRepository,
    leaderboardAuthorization: leaderboardAuthorization,
    elapsedTime: StopwatchElapsedTime(),
  );
  runApp(HexaSuiteApp(suite: suite));
}
