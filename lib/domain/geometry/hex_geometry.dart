import 'dart:math';

import 'coordinate.dart';
import 'hex_coord.dart';
import 'hex_direction.dart';
import 'i_geometry.dart';

final class HexGeometry implements IGeometry {
  const HexGeometry();

  static final _directions = List<HexCoord>.unmodifiable(
    HexDirection.values.map((direction) => direction.offset),
  );

  static final _axes = List<HexCoord>.unmodifiable([
    HexDirection.right.offset,
    HexDirection.downRight.offset,
    HexDirection.downLeft.offset,
  ]);

  @override
  List<HexCoord> getDirections() => _directions;

  @override
  List<HexCoord> getNeighbors(Coordinate coord) {
    final center = _requireHexCoord(coord, 'coord');
    return [
      for (final direction in _directions) center.calculatePosition(direction),
    ];
  }

  @override
  List<HexCoord> getAxes() => _axes;

  @override
  HexCoord rotate(Coordinate offset, int steps) {
    var rotated = _requireHexCoord(offset, 'offset');
    final clockwiseSteps = steps % getRotationSteps();
    for (var step = 0; step < clockwiseSteps; step++) {
      rotated = HexCoord(-rotated.r, rotated.q + rotated.r);
    }
    return rotated;
  }

  @override
  int getRotationSteps() => HexDirection.values.length;

  @override
  List<HexCoord> getCellsInRadius(Coordinate center, int radius) {
    final hexCenter = _requireHexCoord(center, 'center');
    if (radius < 0) {
      throw RangeError.range(radius, 0, null, 'radius');
    }

    final cells = <HexCoord>[];
    for (var q = -radius; q <= radius; q++) {
      // The third cube component, -q - r, must also be within the radius.
      final minR = max(-radius, -q - radius);
      final maxR = min(radius, -q + radius);
      for (var r = minR; r <= maxR; r++) {
        cells.add(HexCoord(hexCenter.q + q, hexCenter.r + r));
      }
    }
    return cells;
  }

  HexCoord _requireHexCoord(Coordinate position, String argumentName) {
    if (position is! HexCoord) {
      throw ArgumentError.value(
        position,
        argumentName,
        'Expected a hex coordinate',
      );
    }
    return position;
  }
}
