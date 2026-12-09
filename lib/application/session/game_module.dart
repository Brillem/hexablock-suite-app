import '../../domain/engine/game_engine.dart';
import '../../domain/game/game_context.dart';
import '../dtos/command_dtos.dart';
import '../dtos/snapshot_dtos.dart';
import '../ports/i_game_session.dart';
import '../ports/i_mappers.dart';
import '../use_cases/save_progress_use_case.dart';
import 'game_session.dart';
import '../../domain/variants/i_variant_factory.dart';

/// Assembles a typed game from a variant factory and its mappers.
final class GameModule<
  TDetails,
  TCellValue,
  TContext extends GameContext<TCellValue, TResult, TContext>,
  TConfig,
  TResult,
  TMove
> {
  GameModule({
    required this._factory,
    required this._mapper,
    required this._moves,
    required this._activeSession,
    required this._events,
    this._saveProgress,
  });

  final IVariantFactory<TCellValue, TContext, TConfig, TResult, TMove> _factory;
  final IStartGameMapper<TDetails, TContext, TConfig> _mapper;
  final IMoveMapper<TMove> _moves;
  final IActiveGameSession _activeSession;
  final IEventMapper _events;
  final SaveProgressUseCase<TResult>? _saveProgress;

  StartGameDto start(StartGameInput<TDetails> input) {
    final config = _mapper.toConfig(input.details);
    final board = _factory.createBoard(config);
    final context = _factory.createInitialState(board, config);
    final engine = GameEngine<TCellValue, TContext, TResult, TMove>(
      rules: _factory.createRules(config),
      initialContext: context,
      history: _factory.createHistory(),
    );
    final view = _mapper.toView(input, context);
    final session = GameSession<TCellValue, TContext, TResult, TMove>(
      engine: engine,
      moves: _moves,
      snapshotOf: (confirmed) => _mapper.toView(input, confirmed).snapshot,
      events: _events,
      onFinished: (result) => _saveProgress?.execute(input.mode, result),
    );
    _activeSession.replace(session);
    return StartGameDto(
      mode: view.mode,
      levelId: view.levelId,
      snapshot: session.current(),
    );
  }
}
