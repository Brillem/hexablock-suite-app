import '../../cells/color.dart';
import '../../cells/stack.dart';
import '../../geometry/coordinate.dart';
import '../../geometry/hex_coord.dart';
import '../../pieces/piece.dart';
import '../../pieces/piece_factory.dart';

/// Builds one-cell pieces holding a stack of 2 to 6 tiles in 1 to 3 colors.
final class SortPieceFactory extends PieceFactory<Stack> {
  SortPieceFactory(super.geometry, Iterable<Color> palette)
    : _palette = List.unmodifiable(palette) {
    if (_palette.isEmpty) {
      throw ArgumentError.value(palette, 'palette', 'The palette is empty');
    }
  }

  static const minTiles = 2;
  static const maxTiles = 6;
  static const maxColors = 3;

  final List<Color> _palette;

  /// Derives the tile count, the color runs and their colors from [value].
  @override
  Piece<Stack> createPiece(int value) {
    var rest = value.abs();
    final length = minTiles + rest % (maxTiles - minTiles + 1);
    rest ~/= maxTiles - minTiles + 1;
    var runs = 1 + rest % maxColors;
    rest ~/= maxColors;
    if (runs > _palette.length) runs = _palette.length;

    final stack = Stack();
    Color? previous;
    for (var run = 0; run < runs; run++) {
      var color = _palette[rest % _palette.length];
      rest ~/= _palette.length;
      // Adjacent runs never share a color, so each run stays distinct.
      if (color == previous) {
        color = _palette[(_palette.indexOf(color) + 1) % _palette.length];
      }
      final size = length ~/ runs + (run < length % runs ? 1 : 0);
      for (var i = 0; i < size; i++) {
        stack.addColor(color);
      }
      previous = color;
    }

    return Piece<Stack>(
      id: nextId(),
      anchor: const HexCoord(0, 0),
      value: stack,
      components: const <Coordinate>[HexCoord(0, 0)],
    );
  }
}
