import '../../ports/i_game_session.dart';

/// Stores the progress of the game in progress when the player leaves it,
/// for variants such as Merge whose runs rarely end.
final class SaveProgressSoFarUseCase {
  const SaveProgressSoFarUseCase(this._activeSession);

  final IActiveGameSession _activeSession;

  Future<void> execute() async =>
      _activeSession.getActive()?.saveProgressSoFar();
}
