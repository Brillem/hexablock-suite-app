import 'package:flutter/material.dart';

import 'adapters/repositories/in_memory_progress_repository.dart';
import 'infrastructure/asset_level_file_source.dart';
import 'infrastructure/hexa_suite_composition.dart';
import 'infrastructure/stopwatch_elapsed_time.dart';
import 'ui/hexa_suite_app.dart';

void main() {
  final suite = HexaSuiteComposition(
    levelFiles: const AssetLevelFileSource(),
    progress: InMemoryProgressRepository(),
    elapsedTime: StopwatchElapsedTime(),
  );
  runApp(HexaSuiteApp(suite: suite));
}
