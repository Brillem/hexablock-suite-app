import 'dart:math';

import '../../board/i_board.dart';
import '../../game/game_outcome.dart';
import '../../game/turn_step_result.dart';
import '../../geometry/coordinate.dart';
import '../../geometry/i_geometry.dart';
import '../../pieces/piece_source.dart';
import '../../rules/i_resolution_model.dart';
import 'merge_context.dart';
import 'merge_slide_movement.dart';

/// Spawns one tile after every second move and decides the outcome.
///
/// Skipping a spawn on every other move leaves room to line tiles up and
/// merge them before the board fills.
///
/// Merging happens inside the move, so the resolution emits no events. The
/// spawn cell comes from a generator fixed by [seed], so the same seed and
/// the same moves always produce the same game.
final class MergeResolution implements IResolutionModel<int, MergeContext> {
  MergeResolution({
    required this.geometry,
    required this.tileSource,
    required int seed,
    this.spawnEvery = defaultSpawnEvery,
  }) : assert(spawnEvery > 0, 'A tile must spawn every 1 or more moves'),
       _random = Random(seed);

  /// A tile spawns after every second move.
  static const defaultSpawnEvery = 2;

  final IGeometry geometry;
  final PieceSource<int> tileSource;
  final Random _random;

  /// How many moves pass between two spawns.
  final int spawnEvery;

  @override
  TurnStepResult<MergeContext> checkResolution(MergeContext context) {
    if (context.moves % spawnEvery == 0) spawnTile(context.board);
    return TurnStepResult(context: context, events: const []);
  }

  /// Victory when a tile reaches the target; defeat when no slide is left.
  @override
  GameOutcome checkEndGame(MergeContext context) {
    final board = context.board;
    for (final position in board.getPositions()) {
      final value = board.getValue(position);
      if (value != null && value >= context.targetValue) {
        return GameOutcome.victory;
      }
    }
    return MergeSlideMovement(geometry).hasAnyMove(board)
        ? GameOutcome.playing
        : GameOutcome.defeat;
  }

  /// Places the next seeded tile in a seeded empty cell and returns that
  /// cell, or null when the board is full.
  Coordinate? spawnTile(IBoard<int> board) {
    final empty = [
      for (final position in board.getPositions())
        if (board.getValue(position) == null) position,
    ];
    if (empty.isEmpty) return null;
    final tiles = tileSource.getNextPieces();
    if (tiles.isEmpty) return null;
    final tile = tiles.first;
    final cell = empty[_random.nextInt(empty.length)];
    for (final component in tile.getComponents()) {
      board.setValue(cell.calculatePosition(component), tile.getValue());
    }
    return cell;
  }
}
