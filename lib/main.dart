import 'package:flutter/material.dart';

import 'adapters/auth/http_auth_repository.dart';
import 'adapters/repositories/in_memory_progress_repository.dart';
import 'infrastructure/asset_level_file_source.dart';
import 'infrastructure/hexa_suite_composition.dart';
import 'infrastructure/network/api_config.dart';
import 'infrastructure/network/http_api_client.dart';
import 'infrastructure/stopwatch_elapsed_time.dart';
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

  final suite = HexaSuiteComposition(
    levelFiles: const AssetLevelFileSource(),
    progress: InMemoryProgressRepository(),
    auth: authRepository,
    elapsedTime: StopwatchElapsedTime(),
  );
  runApp(HexaSuiteApp(suite: suite));
}
