import '../geometry/coordinate.dart';
import '../geometry/i_geometry.dart';
import 'cell_value_copier.dart';
import 'game_board.dart';
import 'i_board.dart';
import 'i_board_shape_spec.dart';
import 'i_board_value_source.dart';
import 'i_builder.dart';

final class BoardBuilder<TCellValue> implements IBuilder<TCellValue> {
  BoardBuilder({required this._geometry, required this._cellValueCopier});

  final IGeometry _geometry;
  final CellValueCopier<TCellValue> _cellValueCopier;
  final _positions = <Coordinate>{};
  final _initialValues = <Coordinate, TCellValue>{};
  final _explicitCells = <Coordinate>{};

  BoardBuilder<TCellValue> withRadius(Coordinate center, int radius) {
    _positions.addAll(_geometry.getCellsInRadius(center, radius));
    return this;
  }

  BoardBuilder<TCellValue> addCell(Coordinate coord) {
    _positions.add(coord);
    return this;
  }

  BoardBuilder<TCellValue> setInitialValue(Coordinate coord, TCellValue value) {
    _requirePosition(coord);
    _initialValues[coord] = value;
    _explicitCells.add(coord);
    return this;
  }

  BoardBuilder<TCellValue> withGeneratedValues(
    IBoardValueSource<TCellValue> source,
    int seed,
  ) {
    final cells = List<Coordinate>.unmodifiable(_positions);
    final generated = Map<Coordinate, TCellValue>.of(
      source.generate(cells, seed),
    );
    // The latest generation replaces earlier generated values, while values
    // set explicitly with setInitialValue always take precedence.
    _initialValues.removeWhere((coord, _) => !_explicitCells.contains(coord));
    for (final entry in generated.entries) {
      _requirePosition(entry.key);
      if (!_explicitCells.contains(entry.key)) {
        _initialValues[entry.key] = entry.value;
      }
    }
    return this;
  }

  BoardBuilder<TCellValue> withShape(IBoardShapeSpec shape) {
    shape.applyTo(this);
    return this;
  }

  @override
  IBoard<TCellValue> build() {
    final cells = <Coordinate, TCellValue?>{};
    for (final coord in _positions) {
      final value = _initialValues[coord];
      cells[coord] = value == null ? null : _cellValueCopier.copy(value);
    }
    return GameBoard<TCellValue>(cells, cellValueCopier: _cellValueCopier);
  }

  void _requirePosition(Coordinate coord) {
    if (!_positions.contains(coord)) {
      throw ArgumentError.value(
        coord,
        'coord',
        'Position is outside the board',
      );
    }
  }
}
