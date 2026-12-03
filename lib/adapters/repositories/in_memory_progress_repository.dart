import '../../application/ports/i_progress_repository.dart';
import '../../domain/game/hexa_modes.dart';
import '../../domain/progress/progress_entry.dart';

/// Keeps progress in memory for the running app.
final class InMemoryProgressRepository implements IProgressRepository {
  final _entries = <(String, HexaModes), List<ProgressEntry>>{};

  @override
  Future<void> save(
    String playerId,
    HexaModes mode,
    ProgressEntry entry,
  ) async {
    _entries.putIfAbsent((playerId, mode), () => []).add(entry);
  }

  @override
  Future<ProgressInfo> load(String playerId, HexaModes mode) async =>
      ProgressInfo(entries: _entries[(playerId, mode)] ?? const []);
}
