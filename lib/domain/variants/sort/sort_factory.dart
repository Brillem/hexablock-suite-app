import '../../board/board_builder.dart';
import '../../board/i_board.dart';
import '../../cells/stack.dart';
import '../../engine/history.dart';
import '../../geometry/i_geometry.dart';
import '../../moves/place_piece.dart';
import '../../pieces/piece_source.dart';
import '../../progress/i_progress_model.dart';
import '../../progress/level_completion_progress.dart';
import '../../progress/results.dart';
import '../../rules/drag_movement.dart';
import '../../rules/game_rules.dart';
import '../i_variant_factory.dart';
import 'sort_context.dart';
import 'sort_level.dart';
import 'sort_piece_factory.dart';
import 'sort_resolution.dart';
import 'sort_score_policy.dart';
import 'stack_cell_value_copier.dart';

/// Hexa Sort family: level-shaped board of stacks, seeded trays, no undo.
final class SortFactory
    implements
        IVariantFactory<Stack, SortContext, SortLevel, SortResult, PlacePiece> {
  SortFactory(this.geometry);

  final IGeometry geometry;
  SortLevel? _sourceLevel;
  PieceSource<Stack>? _source;

  @override
  IBoard<Stack> createBoard(SortLevel config) {
    final builder = BoardBuilder<Stack>(
      geometry: geometry,
      cellValueCopier: const StackCellValueCopier(),
    ).withShape(config.boardShape);
    for (final entry in config.initialValues.entries) {
      builder.setInitialValue(entry.key, entry.value);
    }
    return builder.build();
  }

  @override
  SortContext createInitialState(IBoard<Stack> board, SortLevel config) =>
      SortContext(
        board: board,
        tray: _sourceFor(config).getNextPieces(),
        goalsTarget: config.goalsTarget,
        levelID: config.levelID,
      );

  @override
  GameRules<Stack, SortContext, SortResult, PlacePiece> createRules(
    SortLevel config,
  ) => GameRules(
    movement: const DragMovement<Stack, SortContext, SortResult>(),
    resolutionModel: SortResolution(
      geometry: geometry,
      pieceSource: _sourceFor(config),
    ),
    scorePolicy: const SortScorePolicy(),
  );

  @override
  PieceSource<Stack> createPieceSource(SortLevel config) =>
      SeededPieceSource<Stack>(
        SortPieceFactory(geometry, config.colors),
        config.seed,
      );

  @override
  History<SortContext>? createHistory() => null;

  @override
  IProgressModel<SortResult> createProgressModel() =>
      const LevelCompletionProgress();

  /// The initial tray and later refills share one seeded sequence.
  PieceSource<Stack> _sourceFor(SortLevel config) {
    final source = _source;
    if (source != null && identical(config, _sourceLevel)) return source;
    _sourceLevel = config;
    return _source = createPieceSource(config);
  }
}
