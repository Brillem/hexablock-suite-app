import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import '../dtos/level_dtos.dart';

/// Loads a definition with the concrete details for its mode.
abstract interface class ILevelRepository {
  Future<LevelDto> load(LevelID levelId);
}

/// Lists level identifiers independently of how their details are decoded.
abstract interface class ILevelCatalog {
  Future<List<LevelID>> listLevels(HexaModes mode);
}
