import '../../domain/game/level_id.dart';
import '../dtos/level_dtos.dart';

/// Loads level definitions. The details keep their concrete type.
abstract interface class ILevelRepository {
  Future<LevelDto<Object>> load(LevelID levelId);
}
