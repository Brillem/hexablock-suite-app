import '../../board/board_builder.dart';
import '../../board/cell_value_copier.dart';
import '../../board/i_board.dart';
import '../../board/radius_board_shape.dart';
import '../../engine/history.dart';
import '../../geometry/hex_coord.dart';
import '../../geometry/i_geometry.dart';
import '../../moves/slide_tile.dart';
import '../../pieces/piece_source.dart';
import '../../progress/i_progress_model.dart';
import '../../progress/results.dart';
import '../../progress/score_progress.dart';
import '../../rules/game_rules.dart';
import '../i_variant_factory.dart';
import 'merge_config.dart';
import 'merge_context.dart';
import 'merge_piece_factory.dart';
import 'merge_resolution.dart';
import 'merge_score_policy.dart';
import 'merge_slide_movement.dart';

/// Hexa Merge family: radius-2 board, seeded tiles, one undo and no redo.
final class MergeFactory
    implements
        IVariantFactory<
          int,
          MergeContext,
          MergeConfig,
          ScoreResult,
          SlideTile
        > {
  MergeFactory(this.geometry);

  static const boardRadius = 2;
  static const initialTiles = 2;

  /// Separates the spawn-cell stream from the tile-value stream of a seed.
  static const _cellSeedSalt = 0x5f3759df;

  final IGeometry geometry;
  MergeConfig? _resolutionConfig;
  MergeResolution? _resolution;

  @override
  IBoard<int> createBoard(MergeConfig config) => BoardBuilder<int>(
    geometry: geometry,
    cellValueCopier: const ImmutableCellValueCopier<int>(),
  ).withShape(const RadiusBoardShape(HexCoord(0, 0), boardRadius)).build();

  @override
  MergeContext createInitialState(IBoard<int> board, MergeConfig config) {
    final resolution = _resolutionFor(config);
    for (var i = 0; i < initialTiles; i++) {
      resolution.spawnTile(board);
    }
    return MergeContext(board: board, targetValue: config.targetValue);
  }

  @override
  GameRules<int, MergeContext, ScoreResult, SlideTile> createRules(
    MergeConfig config,
  ) => GameRules(
    movement: MergeSlideMovement(geometry),
    resolutionModel: _resolutionFor(config),
    scorePolicy: const MergeScorePolicy(),
  );

  @override
  PieceSource<int> createPieceSource(MergeConfig config) =>
      SeededPieceSource<int>(
        MergePieceFactory(geometry),
        config.seed,
        batchSize: 1,
      );

  @override
  History<MergeContext>? createHistory() =>
      History(maxDepth: 1, allowRedo: false);

  @override
  IProgressModel<ScoreResult> createProgressModel() => const ScoreProgress();

  /// The initial tiles and later spawns share one seeded sequence.
  MergeResolution _resolutionFor(MergeConfig config) {
    final resolution = _resolution;
    if (resolution != null && identical(config, _resolutionConfig)) {
      return resolution;
    }
    _resolutionConfig = config;
    return _resolution = MergeResolution(
      geometry: geometry,
      tileSource: createPieceSource(config),
      seed: config.seed ^ _cellSeedSalt,
    );
  }
}
