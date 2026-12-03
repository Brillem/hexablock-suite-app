import '../../domain/game/hexa_modes.dart';
import '../../domain/progress/i_progress_model.dart';
import '../ports/i_progress_repository.dart';

/// Translates a final result into progress and stores it, if any.
final class SaveProgressUseCase<TResult> {
  SaveProgressUseCase(
    this._model,
    this._repository, {
    this.playerId = localPlayerId,
  });

  /// The player of this device until accounts are connected.
  static const localPlayerId = 'local';

  final IProgressModel<TResult> _model;
  final IProgressRepository _repository;
  final String playerId;

  Future<void> execute(HexaModes mode, TResult result) async {
    final entry = _model.translate(result);
    if (entry == null) return;
    await _repository.save(playerId, mode, entry);
  }
}
