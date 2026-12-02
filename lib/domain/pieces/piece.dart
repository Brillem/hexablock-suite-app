import '../geometry/coordinate.dart';

final class Piece<TCellValue> {
  Piece({
    required this.id,
    required this.anchor,
    required this._value,
    Iterable<Coordinate> components = const [],
  }) : _components = List.of(components);

  final int id;

  /// The pivot in the piece's local shape coordinates.
  final Coordinate anchor;

  final TCellValue _value;
  final List<Coordinate> _components;

  List<Coordinate> getComponents() => List.unmodifiable(_components);

  TCellValue getValue() => _value;

  void addComponent(Coordinate component) {
    _components.add(component);
  }

  Piece<TCellValue> withComponents(Iterable<Coordinate> components) =>
      Piece<TCellValue>(
        id: id,
        anchor: anchor,
        value: _value,
        components: components,
      );
}
