import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import '../dtos/level_dtos.dart';

/// Loads level definitions. The details keep their concrete type.
abstract interface class ILevelRepository {
  Future<LevelDto<Object>> load(LevelID levelId);

  /// The levels of [mode] in play order.
  Future<List<LevelID>> listLevels(HexaModes mode);
}
