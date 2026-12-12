import '../../application/levels/level_game_ids.dart';
import '../../domain/game/hexa_modes.dart';

/// Names shared with the backend level contract.
abstract final class LevelJson {
  static Iterable<String> get gameIds => LevelGameIds.values;
  static String gameIdOf(HexaModes mode) => LevelGameIds.of(mode);

  static String cellKey(Object? json) {
    final cell = json! as Map<String, Object?>;
    return '${cell['q']},${cell['r']}';
  }
}
