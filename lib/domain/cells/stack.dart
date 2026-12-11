import 'color.dart';

/// A Sort cell value: colored tiles piled bottom to top.
///
/// The [capacity] limit applies to consecutive tiles of the same color,
/// allowing mixed stacks to exceed [capacity] total tiles while lower layers
/// remain underneath.
final class Stack {
  Stack([Iterable<Color> colors = const []]) : _colorStack = List.of(colors) {
    _validateRuns();
  }

  /// The number of consecutive same-color tiles that completes a top run.
  static const capacity = 10;

  /// The tiles from bottom (first) to top (last).
  final List<Color> _colorStack;

  /// The tiles from bottom to top, read-only.
  List<Color> get colors => List.unmodifiable(_colorStack);

  int get length => _colorStack.length;

  bool get isEmpty => _colorStack.isEmpty;

  /// Whether the consecutive top color run has reached [capacity].
  bool get isFull => topRunLength >= capacity;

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

  /// How many more tiles of the [top] color fit before completing [capacity].
  int get remainingTopRunCapacity => capacity - topRunLength;

  /// Puts a tile on top. Throws when adding [color] would exceed [capacity]
  /// consecutive tiles of the same color.
  void addColor(Color color) {
    if (top == color && isFull) {
      throw StateError('The top color run is full');
    }
    _colorStack.add(color);
  }

  /// Takes the top tile off and returns it. Throws when the stack is empty.
  Color removeColor() {
    if (isEmpty) throw StateError('The stack is empty');
    return _colorStack.removeLast();
  }

  /// Removes exactly [capacity] consecutive tiles of the [top] color,
  /// preserving any lower layers, and returns the completed color.
  Color removeCompletedTopRun() {
    if (!isFull) {
      throw StateError('The top color run has not reached capacity');
    }
    final completedColor = top!;
    _colorStack.removeRange(_colorStack.length - capacity, _colorStack.length);
    return completedColor;
  }

  /// A deep copy, so board clones never share tiles.
  Stack clone() => Stack(_colorStack);

  void _validateRuns() {
    Color? current;
    var run = 0;
    for (final color in _colorStack) {
      if (color == current) {
        run++;
      } else {
        current = color;
        run = 1;
      }
      if (run > capacity) {
        throw ArgumentError.value(
          run,
          'colors',
          'A consecutive color run holds at most $capacity tiles',
        );
      }
    }
  }

  @override
  String toString() => 'Stack($_colorStack)';
}
