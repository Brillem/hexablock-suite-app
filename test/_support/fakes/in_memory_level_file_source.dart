import 'package:hexablock_suite/adapters/levels/i_level_file_source.dart';
import 'package:hexablock_suite/domain/game/level_id.dart';

/// Serves level files from memory instead of the app bundle.
final class InMemoryLevelFileSource implements ILevelFileSource {
  InMemoryLevelFileSource({
    required Map<LevelID, String> levels,
    required this.indexFile,
  }) : _levels = Map.of(levels);

  final Map<LevelID, String> _levels;
  final String indexFile;

  @override
  Future<String> read(LevelID levelId) async =>
      _levels[levelId] ?? (throw StateError('No file for $levelId'));

  @override
  Future<String> readIndex() async => indexFile;
}
