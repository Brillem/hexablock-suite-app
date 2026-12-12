import '../ports/i_game_session.dart';

final class InMemoryActiveGameSession implements IActiveGameSession {
  GameSessionId? _current;

  @override
  bool isActive(GameSessionId id) => identical(_current, id);

  @override
  void replace(GameSessionId id) => _current = id;
}
