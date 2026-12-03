import '../../domain/game/hexa_modes.dart';
import '../../domain/progress/progress_entry.dart';

/// Stores and reads the progress of a player.
abstract interface class IProgressRepository {
  Future<void> save(String playerId, HexaModes mode, ProgressEntry entry);

  Future<ProgressInfo> load(String playerId, HexaModes mode);
}
