import '../domain/moves/place_piece.dart';
import '../domain/moves/slide_tile.dart';
import '../application/aspects/journaled_command_handlers.dart';
import '../application/session/game_journal.dart';
import '../application/dtos/saved_game_dtos.dart';
import '../domain/game/hexa_modes.dart';
import '../domain/core/either.dart';
import '../domain/core/game_error.dart';
import '../adapters/mappers/fit_mappers.dart';
import '../application/aspects/authorized_command_handler.dart';
import '../application/dtos/command_dtos.dart';
import '../application/dtos/snapshot_dtos.dart';
import '../application/ports/i_command_authorization.dart';
import '../application/ports/i_command_handler.dart';
import '../application/ports/i_game_actions.dart';
import '../application/ports/i_game_session.dart';
import '../application/ports/i_mappers.dart';
import '../application/use_cases/apply_move_use_case.dart';
import '../application/use_cases/redo_move_use_case.dart';
import '../application/use_cases/undo_move_use_case.dart';
import '../domain/moves/fit_move.dart';

abstract interface class IMoveHandlerFactory<TMove, TActions> {
  TActions create(
    IActiveGameSession active,
    IGameSession<TMove>? session, [
    GameJournal? journal,
  ]);
}

/// Creates a single typed handler for a mode that exposes just one move DTO.
final class SingleMoveHandlerFactory<TDetails extends MoveDetailsDto, TMove>
    implements IMoveHandlerFactory<TMove, MoveHandler<TDetails>> {
  const SingleMoveHandlerFactory(this._mapper);

  final IMoveMapper<TDetails, TMove> _mapper;

  @override
  MoveHandler<TDetails> create(
    IActiveGameSession active,
    IGameSession<TMove>? session, [
    GameJournal? journal,
  ]) => _record(ApplyMoveUseCase(active, session, _mapper), journal);
}

final class FitMoveHandlers {
  const FitMoveHandlers({
    required this.place,
    required this.remove,
    required this.move,
  });

  final MoveHandler<PlaceFitPieceDto> place;
  final MoveHandler<RemoveFitPieceDto> remove;
  final MoveHandler<MoveFitPieceDto> move;
}

final class FitMoveHandlerFactory
    implements IMoveHandlerFactory<FitMove, FitMoveHandlers> {
  const FitMoveHandlerFactory();

  @override
  FitMoveHandlers create(
    IActiveGameSession active,
    IGameSession<FitMove>? session, [
    GameJournal? journal,
  ]) => FitMoveHandlers(
    place: _record(
      ApplyMoveUseCase(active, session, const PlaceFitPieceMapper()),
      journal,
    ),
    remove: _record(
      ApplyMoveUseCase(active, session, const RemoveFitPieceMapper()),
      journal,
    ),
    move: _record(
      ApplyMoveUseCase(active, session, const MoveFitPieceMapper()),
      journal,
    ),
  );
}

abstract interface class IGameActionsSource<TActions> {
  BoundGameActions<TActions>? get current;
}

/// Publishes controls that keep the same session for their entire lifetime.
final class GameSessionBinding<TMove, TActions>
    implements IGameSessionBinder<TMove>, IGameActionsSource<TActions> {
  GameSessionBinding(
    this._active,
    this._moveHandlers,
    this._undoAuthorization, {
    this.journal,
  });
  final GameJournal? journal;
  BoundGameActions<TActions>? _raw;

  final IActiveGameSession _active;
  final IMoveHandlerFactory<TMove, TActions> _moveHandlers;
  final ICommandAuthorization<UndoMoveCommand> _undoAuthorization;
  (GameSessionId, BoundGameActions<TActions>)? _bound;

  @override
  BoundGameActions<TActions>? get current {
    final bound = _bound;
    return bound != null && _active.isActive(bound.$1) ? bound.$2 : null;
  }

  /// Offers the same typed entry points before the first start.
  TActions get moves => current?.moves ?? _moveHandlers.create(_active, null);

  @override
  void bind(IGameSession<TMove> session, GameSnapshotDto initialSnapshot) {
    final undo = UndoMoveUseCase(_active, session);
    final redo = RedoMoveUseCase(_active, session);
    _raw = BoundGameActions(
      initialSnapshot: initialSnapshot,
      moves: _moveHandlers.create(_active, session),
      undo: undo,
      redo: redo,
    );
    final permitted = AuthorizedCommandHandler(undo, _undoAuthorization);
    final recorder = journal;
    final actions = BoundGameActions(
      initialSnapshot: initialSnapshot,
      moves: recorder == null
          ? _raw!.moves
          : _moveHandlers.create(_active, session, recorder),
      undo: recorder == null
          ? permitted
          : JournaledHistoryStep(permitted, recorder, const UndoneStep()),
      redo: recorder == null
          ? redo
          : JournaledHistoryStep(redo, recorder, const RedoneStep()),
    );
    _bound = (session.id, actions);
  }
}

/// Adapts a startup command and its mode-specific controls to a launcher.
final class GameLauncher<TCommand, TActions>
    implements IGameLauncher<TActions> {
  const GameLauncher(this._handler, this._command, this._actions);

  final ICommandHandler<TCommand, StartGameDto> _handler;
  final TCommand _command;
  final IGameActionsSource<TActions> _actions;

  @override
  Future<BoundGameActions<TActions>> start() async {
    final started = await _handler.execute(_command);
    final actions = _actions.current;
    if (actions == null ||
        !identical(actions.initialSnapshot, started.snapshot)) {
      throw StateError(
        'The game was replaced before its controls were attached',
      );
    }
    return actions;
  }
}

MoveHandler<T> _record<T extends MoveDetailsDto>(
  MoveHandler<T> handler,
  GameJournal? journal,
) => journal == null ? handler : JournaledApplyMove(handler, journal);
Future<Either<GameError, GameSnapshotDto>> replayBoundStep(
  HexaModes mode,
  GameSnapshotDto initialSnapshot,
  SavedGameStep step,
  GameSessionBinding<PlacePiece, MoveHandler<PlacePieceDto>> lines,
  GameSessionBinding<SlideTile, MoveHandler<SlideTileDto>> merge,
  GameSessionBinding<PlacePiece, MoveHandler<PlacePieceDto>> sort,
  GameSessionBinding<FitMove, FitMoveHandlers> fit,
) async {
  final actions = switch (mode) {
    HexaModes.hexaLine => lines._raw,
    HexaModes.hexaMerge => merge._raw,
    HexaModes.hexaFit => fit._raw,
    HexaModes.hexaSort => sort._raw,
  };
  if (actions == null || !identical(actions.initialSnapshot, initialSnapshot)) {
    throw StateError("Replay controls belong to a different session");
  }
  if (step is UndoneStep) return actions.undo.execute(const UndoMoveCommand());
  if (step is RedoneStep) return actions.redo.execute(const RedoMoveCommand());
  final details = (step as AppliedMoveStep).details;
  return switch ((mode, details)) {
    (HexaModes.hexaLine, PlacePieceDto d) => _apply(lines._raw!.moves, d),
    (HexaModes.hexaSort, PlacePieceDto d) => _apply(sort._raw!.moves, d),
    (HexaModes.hexaMerge, SlideTileDto d) => _apply(merge._raw!.moves, d),
    (HexaModes.hexaFit, PlaceFitPieceDto d) => _apply(fit._raw!.moves.place, d),
    (HexaModes.hexaFit, RemoveFitPieceDto d) => _apply(
      fit._raw!.moves.remove,
      d,
    ),
    (HexaModes.hexaFit, MoveFitPieceDto d) => _apply(fit._raw!.moves.move, d),
    _ => throw StateError("Wrong move for saved mode"),
  };
}

Future<Either<GameError, GameSnapshotDto>> _apply<T>(
  MoveHandler<T> handler,
  T details,
) async =>
    (await handler.execute(ApplyMoveCommand(details: details)))
        .map((turn) => turn.snapshot);
