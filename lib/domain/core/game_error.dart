/// A rule violation reported by the domain, such as an illegal move.
final class GameError {
  const GameError(this.message);

  final String message;

  @override
  bool operator ==(Object other) =>
      other is GameError && other.message == message;

  @override
  int get hashCode => message.hashCode;

  @override
  String toString() => 'GameError($message)';
}
