import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../application/dtos/cell_dtos.dart';

/// How one hex cell is drawn: a fill, an optional label or a tile stack.
final class CellVisual {
  const CellVisual({required this.fill, this.label, this.stack = const []});

  final Color fill;
  final String? label;

  /// Stack layers from bottom to top (Sort). Empty for flat cells.
  final List<Color> stack;
}

/// Maps cell DTOs to visuals. The single place that knows the palettes.
abstract final class CellPalette {
  static const _named = <String, Color>{
    'red': Color(0xFFEF5350),
    'blue': Color(0xFF42A5F5),
    'green': Color(0xFF66BB6A),
    'yellow': Color(0xFFFFCA28),
    'purple': Color(0xFFAB47BC),
    'orange': Color(0xFFFF7043),
  };

  static const _pieces = <Color>[
    Color(0xFF5C6BC0),
    Color(0xFFFF7043),
    Color(0xFF26A69A),
    Color(0xFFEC407A),
    Color(0xFFFFCA28),
    Color(0xFF8D6E63),
    Color(0xFF42A5F5),
    Color(0xFF9CCC65),
    Color(0xFFAB47BC),
    Color(0xFF26C6DA),
    Color(0xFFFFA726),
    Color(0xFF78909C),
  ];

  static Color named(String name) => _named[name] ?? Colors.grey;

  /// A distinct color per Fit piece ID.
  static Color piece(int id) => _pieces[(id - 1) % _pieces.length];

  /// A warm ramp for Merge values: 2, 4, 8 ... 2048.
  static Color merge(int value) {
    final step = value <= 1 ? 0 : (math.log(value) / math.ln2).round() - 1;
    final t = (step / 10).clamp(0.0, 1.0);
    return HSVColor.lerp(
      const HSVColor.fromAHSV(1, 200, 0.45, 0.85),
      const HSVColor.fromAHSV(1, 340, 0.85, 0.95),
      t,
    )!.toColor();
  }

  /// The visual of a cell value. [numbersArePieces] colors numbers as Fit IDs.
  static CellVisual of(
    CellValueDto<Object> value, {
    bool numbersArePieces = false,
  }) => switch (value.details) {
    NumericCellDetailsDto(:final value) when numbersArePieces => CellVisual(
      fill: piece(value),
    ),
    NumericCellDetailsDto(:final value) => CellVisual(
      fill: merge(value),
      label: '$value',
    ),
    ColorCellDetailsDto(:final name) => CellVisual(fill: named(name)),
    StackCellDetailsDto(:final colors) => CellVisual(
      fill: colors.isEmpty ? Colors.grey : named(colors.last),
      label: '${colors.length}',
      stack: [for (final c in colors) named(c)],
    ),
    _ => const CellVisual(fill: Colors.grey),
  };
}
