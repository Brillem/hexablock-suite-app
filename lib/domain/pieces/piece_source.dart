import 'dart:math';

import 'piece.dart';
import 'piece_factory.dart';

/// Supplies the pieces a variant offers to the player.
abstract class PieceSource<TCellValue> {
  PieceSource(this.pieceFactory);

  final PieceFactory<TCellValue> pieceFactory;

  List<Piece<TCellValue>> getNextPieces();
}

/// Generates [batchSize] pieces per call from a random generator.
class RandomPieceSource<TCellValue> extends PieceSource<TCellValue> {
  RandomPieceSource(super.pieceFactory, {this.batchSize = 3, Random? random})
    : _random = random ?? Random();

  final int batchSize;
  final Random _random;

  @override
  List<Piece<TCellValue>> getNextPieces() => [
    for (var i = 0; i < batchSize; i++)
      pieceFactory.createPiece(_random.nextInt(1 << 30)),
  ];
}

/// A random source whose sequence is fixed by [seed], for reproducible games.
final class SeededPieceSource<TCellValue>
    extends RandomPieceSource<TCellValue> {
  SeededPieceSource(super.pieceFactory, this.seed, {super.batchSize})
    : super(random: Random(seed));

  final int seed;
}

/// Returns the pieces defined by a level once, then nothing.
final class PreloadedPieceSource<TCellValue> extends PieceSource<TCellValue> {
  PreloadedPieceSource(super.pieceFactory, Iterable<int> rawValues)
    : _rawValues = List.unmodifiable(rawValues);

  final List<int> _rawValues;
  bool _delivered = false;

  @override
  List<Piece<TCellValue>> getNextPieces() {
    if (_delivered) return const [];
    _delivered = true;
    return [for (final value in _rawValues) pieceFactory.createPiece(value)];
  }
}
