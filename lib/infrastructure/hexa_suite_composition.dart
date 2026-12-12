import '../adapters/saved_games/in_memory_saved_game_store.dart';
import '../adapters/tutorials/in_memory_tutorial_store.dart';
import '../application/aspects/journaled_command_handlers.dart';
import '../application/dtos/snapshot_dtos.dart';
import '../application/ports/i_level_repository.dart';
import '../application/ports/i_saved_game_store.dart';
import '../application/ports/i_tutorial_progress_store.dart';
import '../application/session/game_journal.dart';
import '../application/session/resumable_elapsed_time.dart';
import '../application/use_cases/describe_level_use_case.dart';
import '../application/use_cases/saved_games/set_game_paused_use_case.dart';
import '../application/use_cases/saved_games/checkpoint_game_use_case.dart';
import '../application/use_cases/saved_games/has_saved_game_use_case.dart';
import '../application/use_cases/saved_games/resume_game_use_case.dart';
import '../application/use_cases/tutorials/mark_tutorial_seen_use_case.dart';
import '../application/use_cases/tutorials/should_show_tutorial_use_case.dart';
import '../adapters/levels/i_level_file_source.dart';
import '../adapters/levels/json_level_repository.dart';
import '../adapters/mappers/event_mapper.dart';
import '../adapters/mappers/fit_mappers.dart';
import '../adapters/mappers/lines_mappers.dart';
import '../adapters/mappers/merge_mappers.dart';
import '../adapters/mappers/sort_mappers.dart';
import '../application/aspects/authenticated_command_authorization.dart';
import '../application/aspects/authorized_command_handler.dart';
import '../application/dtos/auth_dtos.dart';
import '../application/dtos/command_dtos.dart';
import '../application/dtos/leaderboard_dtos.dart';
import '../application/dtos/sync_progress_dtos.dart';
import '../application/ports/i_auth_repository.dart';
import '../application/ports/i_command_authorization.dart';
import '../application/ports/i_command_handler.dart';
import '../application/ports/i_game_actions.dart';
import '../application/ports/i_leaderboard_repository.dart';
import '../application/ports/i_progress_repository.dart';
import '../application/session/game_module_registry.dart';
import '../application/session/game_module.dart';
import '../application/session/in_memory_active_game_session.dart';
import '../application/use_cases/auth/login_use_case.dart';
import '../application/use_cases/auth/logout_use_case.dart';
import '../application/use_cases/auth/register_use_case.dart';
import '../application/use_cases/auth/restore_session_use_case.dart';
import '../application/use_cases/get_leaderboard_use_case.dart';
import '../application/use_cases/list_levels_use_case.dart';
import '../application/use_cases/load_progress_use_case.dart';
import '../application/use_cases/save_progress_use_case.dart';
import '../application/use_cases/start_level_use_case.dart';
import '../application/use_cases/start_run_use_case.dart';
import '../application/use_cases/sync_levels_use_case.dart';
import '../application/use_cases/sync_progress_use_case.dart';
import '../domain/core/either.dart';
import '../domain/game/hexa_modes.dart';
import '../domain/game/level_id.dart';
import '../domain/geometry/hex_geometry.dart';
import '../domain/geometry/i_geometry.dart';
import '../domain/moves/fit_move.dart';
import '../domain/moves/place_piece.dart';
import '../domain/moves/slide_tile.dart';
import '../domain/variants/fit/fit_factory.dart';
import '../domain/variants/fit/i_elapsed_time.dart';
import '../domain/variants/lines/lines_factory.dart';
import '../domain/variants/merge/merge_factory.dart';
import '../domain/variants/sort/sort_factory.dart';
import 'game_session_binding.dart';

/// Composition root: registers each mode with its typed strategies.
final class HexaSuiteComposition {
  factory HexaSuiteComposition({
    required ILevelFileSource levelFiles,
    required IProgressRepository progress,
    ILevelRepository? levelRepository,
    IAuthRepository? auth,
    ITutorialProgressStore? tutorials,
    ISavedGameStore? savedGames,

    SyncProgressUseCase? syncProgress,
    SyncLevelsUseCase? syncLevels,
    ILeaderboardRepository? leaderboardRepository,
    ICommandAuthorization<GetLeaderboardCommand>? leaderboardAuthorization,
    IElapsedTime elapsedTime = const NoElapsedTime(),
    ICommandAuthorization<UndoMoveCommand>? undoAuthorization,
    IGeometry geometry = const HexGeometry(),
  }) {
    final active = InMemoryActiveGameSession();
    final undoAccess = undoAuthorization ?? _AllowUndo();
    final tutorialStore = tutorials ?? InMemoryTutorialStore();
    final savedGameStore = savedGames ?? InMemorySavedGameStore();
    final clock = ResumableElapsedTime(elapsedTime);
    final setGamePaused = SetGamePausedUseCase(clock);
    final journal = GameJournal(savedGameStore, clock);
    final authRepository = auth ?? const _GuestAuthRepository();
    ICommandHandler<
      GetLeaderboardCommand,
      Either<LeaderboardFailure, LeaderboardPageDto>
    >?
    leaderboardHandler;
    if (leaderboardRepository != null) {
      final baseHandler = GetLeaderboardUseCase(leaderboardRepository);
      leaderboardHandler = leaderboardAuthorization != null
          ? AuthorizedCommandHandler(baseHandler, leaderboardAuthorization)
          : baseHandler;
    }

    final lines = LinesFactory(geometry);
    final merge = MergeFactory(geometry);
    final sort = SortFactory(geometry);
    final fit = FitFactory(geometry, elapsedTime: clock);

    final linesActions = GameSessionBinding(
      active,
      const SingleMoveHandlerFactory(PlacePieceMapper()),
      undoAccess,
      journal: journal,
    );
    final mergeActions = GameSessionBinding(
      active,
      SingleMoveHandlerFactory(SlideTileMapper(geometry)),
      undoAccess,
      journal: journal,
    );
    final sortActions = GameSessionBinding(
      active,
      const SingleMoveHandlerFactory(PlacePieceMapper()),
      undoAccess,
      journal: journal,
    );
    final fitActions = GameSessionBinding(
      active,
      const FitMoveHandlerFactory(),
      undoAccess,
      journal: journal,
    );

    final linesModule = GameModule(
      kind: GameStartKind.run,
      factory: lines,
      mapper: const LinesStartGameMapper(),
      binder: linesActions,
      activeSession: active,
      events: const HexEventMapper(),
      saveProgress: SaveProgressUseCase(lines.createProgressModel(), progress),
    );
    final mergeModule = GameModule(
      kind: GameStartKind.run,
      factory: merge,
      mapper: const MergeStartGameMapper(),
      binder: mergeActions,
      activeSession: active,
      events: const HexEventMapper(),
      saveProgress: SaveProgressUseCase(merge.createProgressModel(), progress),
    );
    final sortModule = GameModule(
      kind: GameStartKind.level,
      factory: sort,
      mapper: const SortStartGameMapper(),
      binder: sortActions,
      activeSession: active,
      events: const HexEventMapper(),
      saveProgress: SaveProgressUseCase(sort.createProgressModel(), progress),
    );
    final fitModule = GameModule(
      kind: GameStartKind.level,
      factory: fit,
      mapper: const FitStartGameMapper(),
      binder: fitActions,
      activeSession: active,
      events: const HexEventMapper(),
      saveProgress: SaveProgressUseCase(fit.createProgressModel(), progress),
    );

    final registry = GameModuleRegistry({
      HexaModes.hexaLine: linesModule,
      HexaModes.hexaMerge: mergeModule,
      HexaModes.hexaFit: fitModule,
      HexaModes.hexaSort: sortModule,
    });
    final levels = levelRepository ?? JsonLevelRepository(levelFiles);
    final startRun = StartRunUseCase(registry);
    final startLevel = StartLevelUseCase(levels, registry);
    return HexaSuiteComposition._(
      startRun: JournaledStartRun(startRun, journal),
      startLevel: JournaledStartLevel(startLevel, journal),
      describeLevel: DescribeLevelUseCase(levels),
      linesActions: linesActions,
      mergeActions: mergeActions,
      sortActions: sortActions,
      fitActions: fitActions,
      loadProgress: LoadProgressUseCase(progress),
      listLevels: ListLevelsUseCase(JsonLevelCatalog(levelFiles), progress),
      register: RegisterUseCase(authRepository),
      login: LoginUseCase(authRepository),
      logout: LogoutUseCase(authRepository),
      restoreSession: RestoreSessionUseCase(authRepository),
      syncProgress: syncProgress == null
          ? null
          : AuthorizedCommandHandler(
              syncProgress,
              AuthenticatedCommandAuthorization<EmptyCommand>(authRepository),
            ),
      syncLevels: syncLevels,
      getLeaderboard: leaderboardHandler,
      shouldShowTutorial: ShouldShowTutorialUseCase(tutorialStore),
      markTutorialSeen: MarkTutorialSeenUseCase(tutorialStore),
      resumeGame: ResumeGameUseCase(
        store: savedGameStore,
        journal: journal,
        clock: clock,
        startRun: startRun,
        startLevel: startLevel,
        replayStep: (mode, initialSnapshot, step) => replayBoundStep(
          mode,
          initialSnapshot,
          step,
          linesActions,
          mergeActions,
          sortActions,
          fitActions,
        ),
      ),
      hasSavedGame: HasSavedGameUseCase(savedGameStore),
      checkpointGame: CheckpointGameUseCase(journal),
      setGamePaused: setGamePaused,
      setGamePausedCommand: SetGamePausedCommandHandler(setGamePaused),
    );
  }

  HexaSuiteComposition._({
    required this.startRun,
    required this.startLevel,
    required this.linesActions,
    required this.mergeActions,
    required this.sortActions,
    required this.fitActions,
    required this.loadProgress,
    required this.listLevels,
    required this.register,
    required this.login,
    required this.logout,
    required this.restoreSession,
    required this.syncProgress,
    required this.syncLevels,
    required this.describeLevel,
    required this.getLeaderboard,
    required this.shouldShowTutorial,
    required this.markTutorialSeen,
    required this.resumeGame,
    required this.hasSavedGame,
    required this.checkpointGame,
    required this.setGamePaused,
    required this.setGamePausedCommand,
  });

  final ICommandHandler<StartRunCommand, StartGameDto> startRun;
  final ICommandHandler<StartLevelCommand, StartGameDto> startLevel;
  final DescribeLevelUseCase describeLevel;

  /// Whether a tutorial was never seen and should open.
  final ShouldShowTutorialUseCase shouldShowTutorial;

  /// Records that a tutorial was seen.
  final MarkTutorialSeenUseCase markTutorialSeen;

  /// Restores the game left in progress in a mode, or null when there is none.
  final ResumeGameUseCase resumeGame;

  /// Whether a mode has a game left in progress.
  final HasSavedGameUseCase hasSavedGame;

  /// Saves the game in progress with the current clock (call it on app pause).
  final CheckpointGameUseCase checkpointGame;
  final SetGamePausedUseCase setGamePaused;
  final ICommandHandler<bool, void> setGamePausedCommand;
  final GameSessionBinding<PlacePiece, MoveHandler<PlacePieceDto>> linesActions;
  final GameSessionBinding<SlideTile, MoveHandler<SlideTileDto>> mergeActions;
  final GameSessionBinding<PlacePiece, MoveHandler<PlacePieceDto>> sortActions;
  final GameSessionBinding<FitMove, FitMoveHandlers> fitActions;
  final LoadProgressUseCase loadProgress;
  final ListLevelsUseCase listLevels;

  final RegisterUseCase register;
  final LoginUseCase login;
  final LogoutUseCase logout;
  final RestoreSessionUseCase restoreSession;
  final ICommandHandler<EmptyCommand, SyncProgressResultDto>? syncProgress;
  final SyncLevelsUseCase? syncLevels;
  final ICommandHandler<
    GetLeaderboardCommand,
    Either<LeaderboardFailure, LeaderboardPageDto>
  >?
  getLeaderboard;

  IGameLauncher<MoveHandler<PlacePieceDto>> linesGame(
    LinesOptionsDto options,
  ) => GameLauncher(startRun, options, linesActions);

  IGameLauncher<MoveHandler<SlideTileDto>> mergeGame(MergeOptionsDto options) =>
      GameLauncher(startRun, options, mergeActions);

  IGameLauncher<MoveHandler<PlacePieceDto>> sortGame(LevelID id) =>
      GameLauncher(
        startLevel,
        StartLevelCommand(levelId: _levelFor(id, HexaModes.hexaSort)),
        sortActions,
      );

  IGameLauncher<FitMoveHandlers> fitGame(LevelID id) => GameLauncher(
    startLevel,
    StartLevelCommand(levelId: _levelFor(id, HexaModes.hexaFit)),
    fitActions,
  );

  LevelID _levelFor(LevelID id, HexaModes mode) {
    if (id.getMode() != mode) {
      throw ArgumentError.value(id, 'id', 'Expected ${mode.name}');
    }
    return id;
  }
}

final class _AllowUndo implements ICommandAuthorization<UndoMoveCommand> {
  @override
  Future<void> authorize(UndoMoveCommand command) async {}
}

final class _GuestAuthRepository implements IAuthRepository {
  const _GuestAuthRepository();

  @override
  Future<Either<AuthFailure, AuthSessionDto>> login(
    AuthCredentialsDto credentials,
  ) async =>
      Left(AuthFailure.networkError('Authentication service unavailable.'));

  @override
  Future<void> logout() async {}

  @override
  Future<Either<AuthFailure, AuthSessionDto>> register(
    AuthCredentialsDto credentials,
  ) async =>
      Left(AuthFailure.networkError('Authentication service unavailable.'));

  @override
  Future<AuthSessionDto?> restoreSession() async => null;
}
