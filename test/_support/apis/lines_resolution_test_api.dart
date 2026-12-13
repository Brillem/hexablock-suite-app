import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/cells/color.dart';
import 'package:hexablock_suite/domain/game/game_outcome.dart';
import 'package:hexablock_suite/domain/geometry/hex_coord.dart';
import 'package:hexablock_suite/domain/geometry/hex_geometry.dart';
import 'package:hexablock_suite/domain/pieces/piece.dart';
import 'package:hexablock_suite/domain/pieces/piece_source.dart';
import 'package:hexablock_suite/domain/variants/lines/line_piece_factory.dart';
import 'package:hexablock_suite/domain/variants/lines/lines_config.dart';
import 'package:hexablock_suite/domain/variants/lines/lines_context.dart';
import 'package:hexablock_suite/domain/variants/lines/lines_factory.dart';
import 'package:hexablock_suite/domain/variants/lines/lines_resolution.dart';

/// Shapes of [LinePieceFactory] used by these tests, by raw value.
enum LinesShape {
  singleCell(0, 1),
  domino(1, 2),
  straightTriomino(2, 3);

  const LinesShape(this.rawValue, this.cellCount);

  final int rawValue;
  final int cellCount;
}

/// Testing API that refills a Hexa Lines tray through [LinesResolution] and
/// checks whether every piece of the new tray can be played.
final class LinesResolutionTestApi {
  static const _geometry = HexGeometry();

  final _factory = LinePieceFactory(_geometry);
  late final _ScriptedPieceSource _source = _ScriptedPieceSource(_factory);
  late LinesContext _context;
  late LinesResolution _resolution;

  // --- GIVEN ---

  /// Fills every cell except one in three, so that no line is full and each
  /// empty cell is isolated: only single-cell pieces fit until a placement
  /// clears a line.
  LinesResolutionTestApi givenBoardWithOnlyIsolatedHoles() {
    final board = LinesFactory(_geometry)
        .createBoard(const LinesConfig(seed: 1));
    for (final cell in board.getPositions()) {
      final hex = cell as HexCoord;
      if ((hex.q - hex.r) % 3 != 0) board.setValue(cell, Color.values.first);
    }
    _context = LinesContext(board: board, tray: const []);
    _resolution = LinesResolution(geometry: _geometry, pieceSource: _source);
    return this;
  }

  LinesResolutionTestApi givenSourceDeals(List<List<LinesShape>> batches) {
    _source.batches.addAll([
      for (final batch in batches)
        [for (final shape in batch) _factory.createPiece(shape.rawValue)],
    ]);
    return this;
  }

  /// Repeats [batch] until the refill gives up on finding a playable tray.
  LinesResolutionTestApi givenSourceThenRepeats(List<LinesShape> batch) {
    givenSourceDeals([
      for (var i = 0; i < LinesResolution.maxRefillDraws; i++) batch,
    ]);
    return this;
  }

  // --- WHEN ---

  LinesResolutionTestApi whenTheEmptyTrayIsRefilled() {
    _resolution.checkResolution(_context);
    return this;
  }

  // --- THEN ---

  LinesResolutionTestApi thenTrayShapesAre(List<LinesShape> expected) {
    expect(
      [for (final piece in _context.tray) piece.getComponents().length],
      [for (final shape in expected) shape.cellCount],
    );
    return this;
  }

  LinesResolutionTestApi thenBatchesDrawnAre(int expected) {
    expect(_source.drawn, expected);
    return this;
  }

  LinesResolutionTestApi thenEveryTrayPieceCanBePlayed() {
    expect(
      _resolution.placeableCount(_context, _context.tray),
      _context.tray.length,
    );
    return this;
  }

  LinesResolutionTestApi thenGameIsStillPlaying() {
    expect(_resolution.checkEndGame(_context), GameOutcome.playing);
    return this;
  }
}

final class _ScriptedPieceSource extends PieceSource<Color> {
  _ScriptedPieceSource(super.pieceFactory);

  final batches = <List<Piece<Color>>>[];
  int drawn = 0;

  @override
  List<Piece<Color>> getNextPieces() => batches[drawn++];
}
