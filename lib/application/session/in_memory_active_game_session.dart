import '../ports/i_game_session.dart';

/// Keeps the single game in progress in memory.
final class InMemoryActiveGameSession implements IActiveGameSession {
  IGameSession? _current;

  @override
  IGameSession? getActive() => _current;

  @override
  void replace(IGameSession session) {
    _current = session;
  }
}
