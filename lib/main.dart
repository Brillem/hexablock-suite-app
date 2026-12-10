import 'package:flutter/material.dart';

import 'adapters/auth/http_auth_repository.dart';
import 'adapters/progress/http_progress_remote_gateway.dart';
import 'adapters/progress/hybrid_progress_repository.dart';
import 'adapters/progress/sqlite_progress_repository.dart';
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

  final localDatabase = LocalDatabase();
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

  final suite = HexaSuiteComposition(
    levelFiles: const AssetLevelFileSource(),
    progress: progressRepository,
    auth: authRepository,
    syncProgress: syncProgress,
    elapsedTime: StopwatchElapsedTime(),
  );
  runApp(HexaSuiteApp(suite: suite));
}
