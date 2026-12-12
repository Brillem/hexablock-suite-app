import '../../domain/engine/game_engine.dart';
import '../../domain/game/game_context.dart';
import '../../domain/variants/i_variant_factory.dart';
import '../dtos/command_dtos.dart';
import '../dtos/snapshot_dtos.dart';
import '../ports/i_game_module.dart';
import '../ports/i_game_session.dart';
import '../ports/i_mappers.dart';
import '../use_cases/save_progress_use_case.dart';
import 'game_session.dart';

/// Assembles a typed game from a variant factory and its mappers.
final class GameModule<
  TDetails extends StartGameInput,
  TCellValue,
  TContext extends GameContext<TCellValue, TResult, TContext>,
  TConfig,
  TResult,
  TMove
>
    implements IGameModule {
  GameModule({
    required this.kind,
    required this._factory,
    required this._mapper,
    required this._binder,
    required this._activeSession,
    required this._events,
    this._saveProgress,
  });

  @override
  final GameStartKind kind;

  final IVariantFactory<TCellValue, TContext, TConfig, TResult, TMove> _factory;
  final IStartGameMapper<TDetails, TContext, TConfig> _mapper;
  final IGameSessionBinder<TMove> _binder;
  final IActiveGameSession _activeSession;
  final IEventMapper _events;
  final SaveProgressUseCase<TResult>? _saveProgress;

  @override
  StartGameDto start(StartGameInput input) {
    if (input is! TDetails) {
      throw ArgumentError.value(
        input.runtimeType,
        'input',
        'Expected $TDetails for ${input.mode.name}',
      );
    }
    final config = _mapper.toConfig(input);
    final board = _factory.createBoard(config);
    final context = _factory.createInitialState(board, config);
    final engine = GameEngine<TCellValue, TContext, TResult, TMove>(
      rules: _factory.createRules(config),
      initialContext: context,
      history: _factory.createHistory(),
    );
    final view = _mapper.toView(input, context);
    final session = GameSession(
      engine: engine,
      input: input,
      mapper: _mapper,
      events: _events,
      saveProgress: _saveProgress,
    );
    final snapshot = session.current();
    _binder.bind(session, snapshot);
    _activeSession.replace(session.id);
    return StartGameDto(
      mode: view.mode,
      levelId: view.levelId,
      snapshot: snapshot,
    );
  }
}
