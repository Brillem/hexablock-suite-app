abstract class Coordinate {
  const Coordinate(this._key);

  final String _key;

  Coordinate calculatePosition(Coordinate coord);

  bool equalPosition(Coordinate coord) => this == coord;

  @override
  bool operator ==(other) =>
      other is Coordinate &&
      runtimeType == other.runtimeType &&
      _key == other._key;

  @override
  int get hashCode => (runtimeType, _key).hashCode;
}
