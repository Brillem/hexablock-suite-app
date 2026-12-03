import '../../core/either.dart';
import '../../core/game_error.dart';
import '../../game/game_context.dart';
import '../../game/game_outcome.dart';
import '../../game/level_id.dart';
import '../../geometry/coordinate.dart';
import '../../moves/fit_move_plan.dart';
import '../../pieces/piece.dart';
import '../../progress/results.dart';

/// Hexa Fit state: the figure, the piece catalog and the elapsed time.
///
/// Each board cell holds the ID of the piece covering it. The catalog is the
/// only list of pieces; the tray is derived from the pieces not on the board.
final class FitContext extends GameContext<int, FitResult, FitContext> {
  FitContext({
    required super.board,
    required Map<int, Piece<int>> piecesById,
    required this.levelID,
    this._elapsedTime = 0,
    super.currentScore,
    super.moves,
  }) : _piecesById = Map.of(piecesById);

  final Map<int, Piece<int>> _piecesById;
  final LevelID levelID;
  int _elapsedTime;

  Map<int, Piece<int>> get piecesById => Map.unmodifiable(_piecesById);

  /// Seconds played, as measured by the application.
  int get elapsedTime => _elapsedTime;

  void setElapsedTime(int seconds) {
    _elapsedTime = seconds;
  }

  @override
  FitContext clone() => FitContext(
    board: board.clone(),
    piecesById: {
      for (final entry in _piecesById.entries)
        entry.key: entry.value.withComponents(entry.value.getComponents()),
    },
    levelID: levelID,
    elapsedTime: _elapsedTime,
    currentScore: currentScore,
    moves: moves,
  );

  Piece<int>? findPiece(int id) => _piecesById[id];

  /// The board cells covered by the piece with [id].
  List<Coordinate> findOccupiedCells(int id) => [
    for (final position in board.getPositions())
      if (board.getValue(position) == id) position,
  ];

  /// Whether every cell is on the board and empty.
  bool canOccupy(Iterable<Coordinate> cells) {
    final positions = board.getPositions().toSet();
    return cells.every(
      (cell) => positions.contains(cell) && board.getValue(cell) == null,
    );
  }

  /// Catalog pieces that cover no board cell.
  List<Piece<int>> getAvailablePieces() {
    final placed = {
      for (final position in board.getPositions()) board.getValue(position),
    };
    return [
      for (final piece in _piecesById.values)
        if (!placed.contains(piece.id)) piece,
    ];
  }

  /// Writes the plan cells and stores the piece in its new orientation.
  FitContext applyPlan(FitMovePlan plan) {
    for (final entry in plan.writes.entries) {
      board.setValue(entry.key, entry.value);
    }
    _piecesById[plan.pieceId] = plan.pieceAfter;
    return this;
  }

  @override
  Either<GameError, FitResult> getEndGameResult(GameOutcome outcome) =>
      outcome == GameOutcome.playing
      ? const Left(GameError('The game has not ended'))
      : Right(
          FitResult(
            levelId: levelID,
            outcome: outcome,
            finalScore: currentScore,
          ),
        );
}
