import '../../levels/i_level.dart';
import '../../pieces/piece.dart';

/// A designed Hexa Fit level: a closed figure and the pieces that fill it.
final class FitLevel extends ILevel<int> {
  FitLevel({
    required super.levelID,
    required super.boardShape,
    required List<Piece<int>> pieces,
    required List<int> maxMoves,
    required List<int> maxTimeSeconds,
    super.initialValues,
  }) : pieces = List.unmodifiable(pieces),
       maxMoves = List.unmodifiable(maxMoves),
       maxTimeSeconds = List.unmodifiable(maxTimeSeconds);

  /// Pieces whose value is their ID, with components relative to (0,0).
  final List<Piece<int>> pieces;

  /// Three move thresholds, from the best rating to the worst.
  final List<int> maxMoves;

  /// Three time thresholds in seconds, from the best rating to the worst.
  final List<int> maxTimeSeconds;
}
