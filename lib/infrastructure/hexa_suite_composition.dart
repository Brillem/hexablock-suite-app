import '../adapters/mappers/event_mapper.dart';
import '../adapters/saved_games/in_memory_saved_game_store.dart';
import '../adapters/tutorials/in_memory_tutorial_store.dart';
import '../adapters/levels/i_level_file_source.dart';
import '../adapters/levels/json_level_repository.dart';
import '../adapters/mappers/fit_mappers.dart';
import '../adapters/mappers/lines_mappers.dart';
import '../adapters/mappers/merge_mappers.dart';
import '../adapters/mappers/sort_mappers.dart';
import '../application/aspects/authorized_command_handler.dart';
import '../application/aspects/journaled_command_handlers.dart';
import '../application/dtos/auth_dtos.dart';
import '../application/dtos/command_dtos.dart';
import '../application/dtos/leaderboard_dtos.dart';
import '../application/dtos/level_dtos.dart';
import '../application/dtos/saved_game_dtos.dart';
import '../application/dtos/snapshot_dtos.dart';
import '../application/ports/i_auth_repository.dart';
import '../application/ports/i_command_authorization.dart';
import '../application/ports/i_command_handler.dart';
import '../application/ports/i_leaderboard_repository.dart';
import '../application/ports/i_level_repository.dart';
import '../application/ports/i_progress_repository.dart';
import '../application/ports/i_saved_game_store.dart';
import '../application/ports/i_tutorial_progress_store.dart';
import '../application/session/game_journal.dart';
import '../application/session/game_module.dart';
import '../application/session/game_module_registry.dart';
import '../application/session/in_memory_active_game_session.dart';
import '../application/session/resumable_elapsed_time.dart';
import '../application/use_cases/describe_level_use_case.dart';
import '../application/use_cases/apply_move_use_case.dart';
import '../application/use_cases/auth/login_use_case.dart';
import '../application/use_cases/auth/logout_use_case.dart';
import '../application/use_cases/auth/register_use_case.dart';
import '../application/use_cases/auth/restore_session_use_case.dart';
import '../application/use_cases/get_leaderboard_use_case.dart';
import '../application/use_cases/list_levels_use_case.dart';
import '../application/use_cases/load_progress_use_case.dart';
import '../application/use_cases/save_progress_use_case.dart';
import '../application/use_cases/saved_games/set_game_paused_use_case.dart';
import '../application/use_cases/saved_games/checkpoint_game_use_case.dart';
import '../application/use_cases/saved_games/save_progress_so_far_use_case.dart';
import '../application/use_cases/saved_games/has_saved_game_use_case.dart';
import '../application/use_cases/saved_games/resume_game_use_case.dart';
import '../application/use_cases/start_level_use_case.dart';
import '../application/use_cases/start_run_use_case.dart';
import '../application/use_cases/sync_levels_use_case.dart';
import '../application/use_cases/sync_progress_use_case.dart';
import '../application/use_cases/redo_move_use_case.dart';
import '../application/use_cases/undo_move_use_case.dart';
import '../application/use_cases/tutorials/mark_tutorial_seen_use_case.dart';
import '../application/use_cases/tutorials/should_show_tutorial_use_case.dart';
import '../domain/core/either.dart';
import '../domain/core/game_error.dart';
import '../domain/game/hexa_modes.dart';
import '../domain/geometry/hex_geometry.dart';
import '../domain/geometry/i_geometry.dart';
import '../domain/variants/fit/fit_factory.dart';
import '../domain/variants/fit/i_elapsed_time.dart';
import '../domain/variants/lines/lines_factory.dart';
import '../domain/variants/merge/merge_factory.dart';
import '../domain/variants/sort/sort_factory.dart';

/// Composition root: wires every variant, use case and adapter once.
///
/// Adding a variant means registering one more module here.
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
    final session = InMemoryActiveGameSession();
    final levels = levelRepository ?? JsonLevelRepository(levelFiles);
    final authRepository = auth ?? const _GuestAuthRepository();
    final tutorialStore = tutorials ?? InMemoryTutorialStore();
    final savedGameStore = savedGames ?? InMemorySavedGameStore();
    final clock = ResumableElapsedTime(elapsedTime);
    final journal = GameJournal(savedGameStore, clock);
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

    final registry = GameModuleRegistry({
      HexaModes.hexaLine: (
        GameStartKind.run,
        RegisteredGameModule<LinesOptionsDto>(
          GameModule(
            factory: lines,
            mapper: LinesMappers.start,
            moves: LinesMappers.moves,
            activeSession: session,
            events: const HexEventMapper(),
            saveProgress: SaveProgressUseCase(
              lines.createProgressModel(),
              progress,
            ),
          ).start,
        ),
      ),
      HexaModes.hexaMerge: (
        GameStartKind.run,
        RegisteredGameModule<MergeOptionsDto>(
          GameModule(
            factory: merge,
            mapper: MergeMappers.start,
            moves: MergeMappers.moves(geometry),
            activeSession: session,
            events: const HexEventMapper(),
            saveProgress: SaveProgressUseCase(
              merge.createProgressModel(),
              progress,
            ),
          ).start,
        ),
      ),
      HexaModes.hexaSort: (
        GameStartKind.level,
        RegisteredGameModule<LevelDto<SortLevelDetailsDto>>(
          GameModule(
            factory: sort,
            mapper: SortMappers.start,
            moves: SortMappers.moves,
            activeSession: session,
            events: const HexEventMapper(),
            saveProgress: SaveProgressUseCase(
              sort.createProgressModel(),
              progress,
            ),
          ).start,
        ),
      ),
      HexaModes.hexaFit: (
        GameStartKind.level,
        RegisteredGameModule<LevelDto<FitLevelDetailsDto>>(
          GameModule(
            factory: fit,
            mapper: FitMappers.start,
            moves: FitMappers.moves,
            activeSession: session,
            events: const HexEventMapper(),
            saveProgress: SaveProgressUseCase(
              fit.createProgressModel(),
              progress,
            ),
          ).start,
        ),
      ),
    });

    final startRun = StartRunUseCase(registry);
    final startLevel = StartLevelUseCase(levels, registry);
    final applyMove = ApplyMoveUseCase(session);
    final undoMove = UndoMoveUseCase(session);
    final redoMove = RedoMoveUseCase(session);

    return HexaSuiteComposition._(
      startRun: JournaledStartRun(startRun, journal),
      startLevel: JournaledStartLevel(startLevel, journal),
      applyMove: JournaledApplyMove(applyMove, journal),
      undoMove: JournaledHistoryStep(
        AuthorizedCommandHandler(undoMove, undoAuthorization ?? _AllowUndo()),
        journal,
        const UndoneStep(),
      ),
      redoMove: JournaledHistoryStep(redoMove, journal, const RedoneStep()),
      loadProgress: LoadProgressUseCase(progress),
      listLevels: ListLevelsUseCase(levels, progress),
      describeLevel: DescribeLevelUseCase(levels),
      register: RegisterUseCase(authRepository),
      login: LoginUseCase(authRepository),
      logout: LogoutUseCase(authRepository),
      restoreSession: RestoreSessionUseCase(authRepository),
      syncProgress: syncProgress,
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
        applyMove: applyMove,
        undoMove: undoMove,
        redoMove: redoMove,
      ),
      hasSavedGame: HasSavedGameUseCase(savedGameStore),
      checkpointGame: CheckpointGameUseCase(journal),
      setGamePaused: SetGamePausedUseCase(clock),
      saveProgressSoFar: SaveProgressSoFarUseCase(session),
    );
  }

  HexaSuiteComposition._({
    required this.startRun,
    required this.startLevel,
    required this.applyMove,
    required this.undoMove,
    required this.redoMove,
    required this.loadProgress,
    required this.listLevels,
    required this.describeLevel,
    required this.register,
    required this.login,
    required this.logout,
    required this.restoreSession,
    required this.syncProgress,
    required this.syncLevels,
    required this.getLeaderboard,
    required this.shouldShowTutorial,
    required this.markTutorialSeen,
    required this.resumeGame,
    required this.hasSavedGame,
    required this.checkpointGame,
    required this.setGamePaused,
    required this.saveProgressSoFar,
  });

  final ICommandHandler<StartRunCommand<Object>, StartGameDto> startRun;
  final ICommandHandler<StartLevelCommand, StartGameDto> startLevel;
  final ICommandHandler<
    ApplyMoveCommand<Object>,
    Either<GameError, MoveResultDto>
  >
  applyMove;
  final ICommandHandler<UndoMoveCommand, Either<GameError, GameSnapshotDto>>
  undoMove;
  final ICommandHandler<RedoMoveCommand, Either<GameError, GameSnapshotDto>>
  redoMove;
  final LoadProgressUseCase loadProgress;

  /// Lists the levels of Fit and Sort with lock and progress state.
  final ListLevelsUseCase listLevels;
  final DescribeLevelUseCase describeLevel;

  final RegisterUseCase register;
  final LoginUseCase login;
  final LogoutUseCase logout;
  final RestoreSessionUseCase restoreSession;
  final SyncProgressUseCase? syncProgress;
  final SyncLevelsUseCase? syncLevels;
  final ICommandHandler<
    GetLeaderboardCommand,
    Either<LeaderboardFailure, LeaderboardPageDto>
  >?
  getLeaderboard;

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

  /// Stores a Merge run's best so far (call it when the player leaves).
  final SaveProgressSoFarUseCase saveProgressSoFar;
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
