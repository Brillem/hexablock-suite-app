import 'color.dart';

/// A Sort cell value: colored tiles piled bottom to top, at most [capacity].
final class Stack {
  Stack([Iterable<Color> colors = const []]) : _colorStack = List.of(colors) {
    if (_colorStack.length > capacity) {
      throw ArgumentError.value(
        _colorStack.length,
        'colors',
        'A stack holds at most $capacity tiles',
      );
    }
  }

  /// The maximum number of tiles a stack can hold.
  static const capacity = 10;

  /// The tiles from bottom (first) to top (last).
  final List<Color> _colorStack;

  /// The tiles from bottom to top, read-only.
  List<Color> get colors => List.unmodifiable(_colorStack);

  int get length => _colorStack.length;

  bool get isEmpty => _colorStack.isEmpty;

  bool get isFull => _colorStack.length >= capacity;

  /// The top tile color, or null when the stack is empty.
  Color? get top => _colorStack.isEmpty ? null : _colorStack.last;

  /// How many consecutive tiles of the [top] color sit on top.
  int get topRunLength {
    final color = top;
    if (color == null) return 0;
    var count = 0;
    for (var i = _colorStack.length - 1; i >= 0; i--) {
      if (_colorStack[i] != color) break;
      count++;
    }
    return count;
  }

  /// Puts a tile on top. Throws when the stack is already full.
  void addColor(Color color) {
    if (isFull) throw StateError('The stack is full');
    _colorStack.add(color);
  }

  /// Takes the top tile off and returns it. Throws when the stack is empty.
  Color removeColor() {
    if (isEmpty) throw StateError('The stack is empty');
    return _colorStack.removeLast();
  }

  /// A deep copy, so board clones never share tiles.
  Stack clone() => Stack(_colorStack);

  @override
  String toString() => 'Stack($_colorStack)';
}
