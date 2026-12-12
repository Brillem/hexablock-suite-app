import '../../board/board_builder.dart';
import '../../board/cell_value_copier.dart';
import '../../board/i_board.dart';
import '../../engine/history.dart';
import '../../geometry/i_geometry.dart';
import '../../moves/fit_move.dart';
import '../../pieces/piece_source.dart';
import '../../progress/i_progress_model.dart';
import '../../progress/results.dart';
import '../../progress/star_level_progress.dart';
import '../../rules/game_rules.dart';
import '../../rules/rotate.dart';
import '../i_variant_factory.dart';
import 'drag_and_replace_movement.dart';
import 'fit_context.dart';
import 'fit_level.dart';
import 'fit_resolution.dart';
import 'fit_score_policy.dart';
import 'i_elapsed_time.dart';

/// Hexa Fit family: designed figures, rotating pieces, unlimited undo.
final class FitFactory
    implements IVariantFactory<int, FitContext, FitLevel, FitResult, FitMove> {
  const FitFactory(this.geometry, {this.elapsedTime = const NoElapsedTime()});

  final IGeometry geometry;

  /// Measures each attempt; restarted whenever a level starts.
  final IElapsedTime elapsedTime;

  @override
  IBoard<int> createBoard(FitLevel level) {
    final builder = BoardBuilder<int>(
      geometry: geometry,
      cellValueCopier: const ImmutableCellValueCopier<int>(),
    ).withShape(level.boardShape);
    for (final entry in level.initialValues.entries) {
      builder.setInitialValue(entry.key, entry.value);
    }
    return builder.build();
  }

  @override
  FitContext createInitialState(IBoard<int> board, FitLevel level) =>
      FitContext(
        board: board,
        piecesById: {for (final piece in level.pieces) piece.id: piece},
        levelID: level.levelID,
      );

  @override
  GameRules<int, FitContext, FitResult, FitMove> createRules(FitLevel level) {
    elapsedTime.start();
    return GameRules(
      movement: DragAndReplaceMovement(
        Rotate(geometry),
        elapsedTime: elapsedTime,
      ),
      resolutionModel: const FitResolution(),
      scorePolicy: FitScorePolicy(
        maxMoves: level.maxMoves,
        maxTimeSeconds: level.maxTimeSeconds,
      ),
    );
  }

  /// The pieces come with the level, so Fit needs no piece source.
  @override
  PieceSource<int>? createPieceSource(FitLevel level) => null;

  @override
  History<FitContext> createHistory() => History<FitContext>();

  @override
  IProgressModel<FitResult> createProgressModel() => const StarLevelProgress();
}
