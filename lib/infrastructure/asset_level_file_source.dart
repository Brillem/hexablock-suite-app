import 'package:flutter/services.dart';

import '../adapters/levels/i_level_file_source.dart';
import '../adapters/levels/level_json.dart';
import '../domain/game/level_id.dart';

/// Reads the levels bundled with the app under `assets/levels/`.
final class AssetLevelFileSource implements ILevelFileSource {
  const AssetLevelFileSource({this._bundle});

  final AssetBundle? _bundle;

  AssetBundle get _assets => _bundle ?? rootBundle;

  @override
  Future<String> read(LevelID levelId) => _assets.loadString(
    'assets/levels/${LevelJson.gameIdOf(levelId.getMode())}/${levelId.id}.json',
  );

  @override
  Future<String> readIndex() => _assets.loadString('assets/levels/index.json');
}
