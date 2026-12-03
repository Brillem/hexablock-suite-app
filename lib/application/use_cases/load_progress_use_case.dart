import '../../domain/game/hexa_modes.dart';
import '../../domain/progress/progress_entry.dart';
import '../ports/i_progress_repository.dart';
import 'save_progress_use_case.dart';

/// Reads the stored progress of a player in one mode.
final class LoadProgressUseCase {
  LoadProgressUseCase(this._repository);

  final IProgressRepository _repository;

  Future<ProgressInfo> execute(
    HexaModes mode, {
    String playerId = SaveProgressUseCase.localPlayerId,
  }) => _repository.load(playerId, mode);
}
