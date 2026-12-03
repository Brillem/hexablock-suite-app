import '../../domain/game/level_id.dart';

/// Reads raw level files and the level index.
abstract interface class ILevelFileSource {
  Future<String> read(LevelID levelId);

  /// The index file: `{"fit": [ids...], "sort": [ids...]}`.
  Future<String> readIndex();
}
