import '../../cells/color.dart';
import '../../cells/stack.dart';
import '../../levels/i_level.dart';

/// A designed Hexa Sort level: goal count, tray seed and color palette.
final class SortLevel extends ILevel<Stack> {
  SortLevel({
    required super.levelID,
    required super.boardShape,
    super.initialValues,
    required this.goalsTarget,
    required this.seed,
    required Iterable<Color> colors,
  }) : colors = List.unmodifiable(colors) {
    if (this.colors.isEmpty) {
      throw ArgumentError.value(colors, 'colors', 'The palette is empty');
    }
  }

  /// Completed stacks needed to win.
  final int goalsTarget;

  /// Seed of the tray sequence, so an attempt is reproducible.
  final int seed;

  /// The colors the tray stacks are drawn from.
  final List<Color> colors;
}
