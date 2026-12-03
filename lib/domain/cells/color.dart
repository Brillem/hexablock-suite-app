/// A tile color from the shared catalog.
final class Color {
  const Color._(this.name);

  static const red = Color._('red');
  static const blue = Color._('blue');
  static const green = Color._('green');
  static const yellow = Color._('yellow');
  static const purple = Color._('purple');
  static const orange = Color._('orange');

  static const values = [red, blue, green, yellow, purple, orange];

  final String name;

  /// Returns the catalog color with [name].
  static Color byName(String name) => values.firstWhere(
    (color) => color.name == name,
    orElse: () => throw ArgumentError.value(name, 'name', 'Unknown color'),
  );

  @override
  String toString() => name;
}
