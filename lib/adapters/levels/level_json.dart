import '../../domain/game/hexa_modes.dart';

/// Names shared with the backend level contract.
abstract final class LevelJson {
  static const _gameIds = {
    HexaModes.hexaFit: 'fit',
    HexaModes.hexaSort: 'sort',
  };

  static String gameIdOf(HexaModes mode) =>
      _gameIds[mode] ??
      (throw ArgumentError.value(mode, 'mode', 'Not a level-based mode'));

  static String cellKey(Object? json) {
    final cell = json! as Map<String, Object?>;
    return '${cell['q']},${cell['r']}';
  }
}
