import '../../domain/game/hexa_modes.dart';

/// Backend game ids of the modes that play predefined levels.
abstract final class LevelGameIds {
  static const _gameIds = {
    HexaModes.hexaFit: 'fit',
    HexaModes.hexaSort: 'sort',
  };

  static Iterable<String> get values => _gameIds.values;

  static String of(HexaModes mode) =>
      _gameIds[mode] ??
      (throw ArgumentError.value(mode, 'mode', 'Not a level-based mode'));
}
