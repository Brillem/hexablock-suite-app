import '../board/i_board.dart';
import '../engine/history.dart';
import '../game/game_context.dart';
import '../pieces/piece_source.dart';
import '../progress/i_progress_model.dart';
import '../rules/game_rules.dart';

/// Abstract Factory: builds the whole family of objects of one variant.
abstract interface class IVariantFactory<
  TCellValue,
  TContext extends GameContext<TCellValue, TResult, TContext>,
  TConfig,
  TResult,
  TMove
> {
  IBoard<TCellValue> createBoard(TConfig config);

  TContext createInitialState(IBoard<TCellValue> board, TConfig config);

  GameRules<TCellValue, TContext, TResult, TMove> createRules(TConfig config);

  PieceSource<TCellValue>? createPieceSource(TConfig config);

  /// Null means the variant has no undo.
  History<TContext>? createHistory();

  IProgressModel<TResult> createProgressModel();
}
