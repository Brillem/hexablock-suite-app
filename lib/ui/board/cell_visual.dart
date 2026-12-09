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
    'red': Color(0xFFE0343A),
    'blue': Color(0xFF2F7DE1),
    'green': Color(0xFF3FBF7F),
    'yellow': Color(0xFFF2B233),
    'purple': Color(0xFF8E4FD6),
    'orange': Color(0xFFF07A2A),
  };

  static const _pieces = <Color>[
    Color(0xFF2F7DE1),
    Color(0xFFF07A2A),
    Color(0xFF3FBF7F),
    Color(0xFFE85DA8),
    Color(0xFFF2B233),
    Color(0xFF8E4FD6),
    Color(0xFF3CC8D8),
    Color(0xFFE0343A),
    Color(0xFF7FCB45),
    Color(0xFFB8793E),
    Color(0xFF5A6FD6),
    Color(0xFF9AA6B2),
  ];

  /// Merge ladder, cool to warm, ending in gold: 2, 4, 8 ... 2048.
  static const _mergeLadder = <Color>[
    Color(0xFF3CC8D8),
    Color(0xFF2F7DE1),
    Color(0xFF3FBF7F),
    Color(0xFF8E4FD6),
    Color(0xFFE85DA8),
    Color(0xFFF07A2A),
    Color(0xFFE0343A),
    Color(0xFFF2B233),
    Color(0xFFF7C94E),
    Color(0xFFFBD96A),
    Color(0xFFFFE58A),
  ];

  static Color named(String name) => _named[name] ?? Colors.grey;

  /// A distinct color per Fit piece ID.
  static Color piece(int id) => _pieces[(id - 1) % _pieces.length];

  /// A ladder for Merge values: 2, 4, 8 ... 2048, high values in gold.
  static Color merge(int value) {
    final step = value <= 1 ? 0 : (math.log(value) / math.ln2).round() - 1;
    return _mergeLadder[step.clamp(0, _mergeLadder.length - 1)];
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
