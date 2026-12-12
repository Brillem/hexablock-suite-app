import '../../board/board_builder.dart';
import '../../board/cell_value_copier.dart';
import '../../board/i_board.dart';
import '../../board/radius_board_shape.dart';
import '../../cells/color.dart';
import '../../engine/history.dart';
import '../../geometry/hex_coord.dart';
import '../../geometry/i_geometry.dart';
import '../../moves/place_piece.dart';
import '../../pieces/piece_source.dart';
import '../../progress/i_progress_model.dart';
import '../../progress/results.dart';
import '../../progress/score_progress.dart';
import '../../rules/drag_movement.dart';
import '../../rules/game_rules.dart';
import '../i_variant_factory.dart';
import 'line_piece_factory.dart';
import 'lines_config.dart';
import 'lines_context.dart';
import 'lines_resolution.dart';
import 'lines_score_policy.dart';

/// Hexa Lines family: radius-4 board, seeded trays, no undo.
final class LinesFactory
    implements
        IVariantFactory<
          Color,
          LinesContext,
          LinesConfig,
          ScoreResult,
          PlacePiece
        > {
  LinesFactory(this.geometry);

  static const boardRadius = 4;

  final IGeometry geometry;
  LinesConfig? _sourceConfig;
  PieceSource<Color>? _source;

  @override
  IBoard<Color> createBoard(LinesConfig config) => BoardBuilder<Color>(
    geometry: geometry,
    cellValueCopier: const ImmutableCellValueCopier<Color>(),
  ).withShape(const RadiusBoardShape(HexCoord(0, 0), boardRadius)).build();

  @override
  LinesContext createInitialState(IBoard<Color> board, LinesConfig config) =>
      LinesContext(board: board, tray: _sourceFor(config).getNextPieces());

  @override
  GameRules<Color, LinesContext, ScoreResult, PlacePiece> createRules(
    LinesConfig config,
  ) => GameRules(
    movement: const DragMovement<Color, LinesContext, ScoreResult>(),
    resolutionModel: LinesResolution(
      geometry: geometry,
      pieceSource: _sourceFor(config),
    ),
    scorePolicy: const LinesScorePolicy(),
  );

  @override
  PieceSource<Color> createPieceSource(LinesConfig config) =>
      SeededPieceSource<Color>(LinePieceFactory(geometry), config.seed);

  @override
  History<LinesContext>? createHistory() => null;

  @override
  IProgressModel<ScoreResult> createProgressModel() => const ScoreProgress();

  /// The initial tray and later refills share one seeded sequence.
  PieceSource<Color> _sourceFor(LinesConfig config) {
    final source = _source;
    if (source != null && identical(config, _sourceConfig)) return source;
    _sourceConfig = config;
    return _source = createPieceSource(config);
  }
}
