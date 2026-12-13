import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/repositories/in_memory_progress_repository.dart';
import 'package:hexablock_suite/adapters/saved_games/in_memory_saved_game_store.dart';
import 'package:hexablock_suite/application/dtos/cell_dtos.dart';
import 'package:hexablock_suite/application/dtos/command_dtos.dart';
import 'package:hexablock_suite/application/dtos/event_dtos.dart';
import 'package:hexablock_suite/application/dtos/level_dtos.dart';
import 'package:hexablock_suite/application/dtos/saved_game_dtos.dart';
import 'package:hexablock_suite/application/dtos/snapshot_dtos.dart';
import 'package:hexablock_suite/application/ports/i_command_authorization.dart';
import 'package:hexablock_suite/application/ports/i_saved_game_store.dart';
import 'package:hexablock_suite/domain/core/either.dart';
import 'package:hexablock_suite/domain/core/game_error.dart';
import 'package:hexablock_suite/domain/game/game_outcome.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';
import 'package:hexablock_suite/domain/game/level_id.dart';
import 'package:hexablock_suite/domain/progress/progress_entry.dart';
import 'package:hexablock_suite/infrastructure/hexa_suite_composition.dart';

import '../fakes/denying_authorization.dart';
import '../fakes/failing_saved_game_store.dart';
import '../fakes/fixed_elapsed_time.dart';
import '../fakes/in_memory_level_file_source.dart';
import '../mothers/level_file_mother.dart';

/// Testing API: drives the use cases with the real game core behind them.
///
/// Only the outer ports are replaced: level files, progress storage, the
/// clock and authorization. Tests talk in game terms through this class.
final class HexaSuiteTestApi {
  final _progress = InMemoryProgressRepository();
  final _clock = FixedElapsedTime(0);
  ICommandAuthorization<UndoMoveCommand>? _undoAuthorization;
  ISavedGameStore _savedGames = InMemorySavedGameStore();
  late HexaSuiteComposition _suite = _compose();

  /// Builds the app over the same device storage, as a fresh launch does.
  HexaSuiteComposition _compose() => HexaSuiteComposition(
    levelFiles: InMemoryLevelFileSource(
      levels: {
        const LevelID(HexaModes.hexaFit, LevelFileMother.fitDominoLevelId):
            LevelFileMother.fitDominoLevel(),
        const LevelID(HexaModes.hexaFit, LevelFileMother.fitTwoDominoLevelId):
            LevelFileMother.fitTwoDominoLevel(),
        const LevelID(HexaModes.hexaFit, LevelFileMother.fitOpenRowLevelId):
            LevelFileMother.fitOpenRowLevel(),
        const LevelID(HexaModes.hexaSort, LevelFileMother.sortStarterLevelId):
            LevelFileMother.sortStarterLevel(),
        const LevelID(HexaModes.hexaSort, LevelFileMother.sortSplitRunLevelId):
            LevelFileMother.sortSplitRunLevel(),
      },
      indexFile: LevelFileMother.index(),
    ),
    progress: _progress,
    elapsedTime: _clock,
    undoAuthorization: _undoAuthorization,
    savedGames: _savedGames,
  );

  StartGameDto? _started;
  Object? _startFailure;
  Either<GameError, GameSnapshotDto>? _lastMove;
  List<GameEventDto> _lastEvents = const [];
  String? _slideOrigin;
  Object? _undoFailure;
  GameSnapshotDto? _snapshotBeforeMove;
  ProgressInfo? _loadedProgress;
  List<LevelEntryDto>? _listedLevels;
  bool? _tutorialShouldShow;
  String? _fingerprintBeforeRestart;
  ResumedGameDto? _resumed;
  bool _resumeAttempted = false;
  bool? _hasSavedGame;
  LevelDto<Object>? _describedLevel;

  // --- GIVEN ---

  HexaSuiteTestApi givenUndoIsDeniedToThePlayer() {
    _undoAuthorization = const DenyingAuthorization<UndoMoveCommand>();
    return this;
  }

  Future<HexaSuiteTestApi> givenALinesGameInProgress() =>
      whenFreePlayStarts(HexaModes.hexaLine);

  Future<HexaSuiteTestApi> givenAMergeGameInProgress() =>
      whenFreePlayStarts(HexaModes.hexaMerge);

  Future<HexaSuiteTestApi> givenTheFitDominoLevelInProgress() =>
      whenLevelStarts(HexaModes.hexaFit, LevelFileMother.fitDominoLevelId);

  Future<HexaSuiteTestApi> givenTheFitOpenRowLevelInProgress() =>
      whenLevelStarts(HexaModes.hexaFit, LevelFileMother.fitOpenRowLevelId);

  Future<HexaSuiteTestApi> givenTheFitTwoDominoLevelInProgress() =>
      whenLevelStarts(HexaModes.hexaFit, LevelFileMother.fitTwoDominoLevelId);

  int get firstTrayPieceSize =>
      _currentSnapshot.visiblePieces.first.components.length;

  Future<HexaSuiteTestApi> givenAFirstPiecePlacedInTheCenter() async {
    await whenTheFirstTrayPieceIsPlacedAt('0,0');
    _snapshot(_lastMove!);
    return this;
  }

  Future<HexaSuiteTestApi> givenTheTutorialWasSeen(String tutorialId) async {
    await _suite.markTutorialSeen.execute(tutorialId);
    return this;
  }

  HexaSuiteTestApi givenTheDeviceCannotSaveGames() {
    _savedGames = FailingSavedGameStore();
    return this;
  }

  HexaSuiteTestApi givenTheClockShowsSeconds(int seconds) {
    _clock.seconds = seconds;
    return this;
  }

  /// Leaves on the device a saved game whose moves no longer replay.
  Future<HexaSuiteTestApi> givenASavedLinesGameThatCannotBeReplayed() async {
    await _savedGames.save(
      SavedGameDto(
        mode: HexaModes.hexaLine,
        start: const SavedRunStart(options: LinesOptionsDto(seed: 42)),
        steps: const [
          AppliedMoveStep(details: PlacePieceDto(pieceId: 999, anchor: '9,9')),
        ],
        elapsedSeconds: 0,
      ),
    );
    return this;
  }

  /// Leaves on the device a Fit save whose second move no longer replays, so
  /// a resume starts the level, places the first domino and then fails.
  Future<HexaSuiteTestApi>
  givenASavedFitGameThatBreaksAfterItsFirstMove() async {
    await _savedGames.save(
      SavedGameDto(
        mode: HexaModes.hexaFit,
        start: const SavedLevelStart(
          levelId: LevelID(
            HexaModes.hexaFit,
            LevelFileMother.fitTwoDominoLevelId,
          ),
        ),
        steps: const [
          AppliedMoveStep(
            details: PlaceFitPieceDto(
              pieceId: 1,
              anchor: '0,0',
              rotationSteps: 0,
            ),
          ),
          AppliedMoveStep(
            details: PlaceFitPieceDto(
              pieceId: 999,
              anchor: '9,9',
              rotationSteps: 0,
            ),
          ),
        ],
        elapsedSeconds: 0,
      ),
    );
    return this;
  }

  // --- WHEN ---

  /// Closes the app without finishing the game and opens it again.
  Future<HexaSuiteTestApi> whenTheAppRestarts() async {
    _fingerprintBeforeRestart = _fingerprint(_currentSnapshot);
    _suite = _compose();
    _clock.seconds = 0;
    _started = null;
    _lastMove = null;
    _snapshotBeforeMove = null;
    return this;
  }

  Future<HexaSuiteTestApi> whenTheSavedGameIsResumed(HexaModes mode) async {
    _resumeAttempted = true;
    _resumed = await _suite.resumeGame.execute(mode);
    final resumed = _resumed;
    if (resumed != null) _started = resumed.game;
    return this;
  }

  Future<HexaSuiteTestApi> whenTheSavedGameIsCheckedFor(HexaModes mode) async {
    _hasSavedGame = await _suite.hasSavedGame.execute(mode);
    return this;
  }

  Future<HexaSuiteTestApi> whenLevelIsDescribed(HexaModes mode, int id) async {
    _describedLevel = await _suite.describeLevel.execute(LevelID(mode, id));
    return this;
  }

  HexaSuiteTestApi whenTheGameIsPaused() {
    _suite.setGamePaused.execute(true);
    return this;
  }

  HexaSuiteTestApi whenTheGameIsUnpaused() {
    _suite.setGamePaused.execute(false);
    return this;
  }

  /// The player leaves the game screen with the run still in progress.
  Future<HexaSuiteTestApi> whenThePlayerLeavesTheGame() async {
    await _suite.saveProgressSoFar.execute();
    return this;
  }

  Future<HexaSuiteTestApi> whenTheGameIsCheckpointed() async {
    await _suite.checkpointGame.execute();
    return this;
  }

  Future<HexaSuiteTestApi> whenTheSecondDominoIsPlacedAfterSeconds(
    int seconds,
  ) {
    _clock.seconds = seconds;
    return whenTheSecondDominoIsPlacedAtTheEnd();
  }

  Future<HexaSuiteTestApi> whenTheTutorialIsCheckedFor(
    String tutorialId,
  ) async {
    _tutorialShouldShow = await _suite.shouldShowTutorial.execute(tutorialId);
    return this;
  }

  Future<HexaSuiteTestApi> whenFreePlayStarts(HexaModes mode) =>
      _start(StartRunCommand<Object>(mode: mode, options: _optionsFor(mode)));

  /// Starts Merge with only a seed, so the default goal applies.
  Future<HexaSuiteTestApi> whenMergeStartsWithoutAGoal() => _start(
    const StartRunCommand<Object>(
      mode: HexaModes.hexaMerge,
      options: MergeOptionsDto(seed: 11),
    ),
  );

  Future<HexaSuiteTestApi> whenFreePlayStartsWithOptionsOf(
    HexaModes mode,
    HexaModes optionsMode,
  ) => _start(
    StartRunCommand<Object>(mode: mode, options: _optionsFor(optionsMode)),
  );

  Future<HexaSuiteTestApi> whenLevelStarts(HexaModes mode, int id) async {
    _forgetThePreviousGame();
    try {
      _started = await _suite.startLevel.execute(
        StartLevelCommand(levelId: LevelID(mode, id)),
      );
    } catch (error) {
      _startFailure = error;
    }
    return this;
  }

  Future<HexaSuiteTestApi> whenTheFirstTrayPieceIsPlacedAt(String cell) async {
    final piece = _currentSnapshot.visiblePieces.first;
    return _move(PlacePieceDto(pieceId: piece.id, anchor: cell));
  }

  Future<HexaSuiteTestApi> whenAMoveIsSentWithoutAGame() =>
      _move(const PlacePieceDto(pieceId: 1, anchor: '0,0'));

  Future<HexaSuiteTestApi> whenTheDominoIsPlacedAfterSeconds(int seconds) {
    _clock.seconds = seconds;
    return _move(
      const PlaceFitPieceDto(pieceId: 1, anchor: '0,0', rotationSteps: 0),
    );
  }

  /// Slides the first tile, trying each direction until one changes the board.
  Future<HexaSuiteTestApi> whenATileSlides() async {
    final origin = _currentSnapshot.board.filledCells.keys.first;
    _slideOrigin = origin;
    for (final direction in const [
      '1,0',
      '0,1',
      '-1,1',
      '-1,0',
      '0,-1',
      '1,-1',
    ]) {
      await _move(SlideTileDto(origin: origin, direction: direction));
      if (_lastMove!.isRight) return this;
    }
    fail('No slide changed the board from $origin');
  }

  Future<HexaSuiteTestApi> whenThePlayerUndoes() async {
    try {
      _lastMove = await _suite.undoMove.execute(const UndoMoveCommand());
    } catch (error) {
      _undoFailure = error;
    }
    return this;
  }

  Future<HexaSuiteTestApi> whenTheFirstDominoIsPlacedAtTheStart() => _move(
    const PlaceFitPieceDto(pieceId: 1, anchor: '0,0', rotationSteps: 0),
  );

  Future<HexaSuiteTestApi> whenTheSecondDominoIsPlacedAtTheEnd() => _move(
    const PlaceFitPieceDto(pieceId: 2, anchor: '2,0', rotationSteps: 0),
  );

  Future<HexaSuiteTestApi> whenThePlacedDominoIsMovedBy(String offset) =>
      _move(MoveFitPieceDto(pieceId: 1, offset: offset));

  Future<HexaSuiteTestApi> whenThePlayerRedoes() async {
    _lastMove = await _suite.redoMove.execute(const RedoMoveCommand());
    return this;
  }

  Future<HexaSuiteTestApi> whenTheLevelsAreListed(HexaModes mode) async {
    _listedLevels = await _suite.listLevels.execute(mode);
    return this;
  }

  Future<HexaSuiteTestApi> whenProgressIsLoaded(HexaModes mode) async {
    _loadedProgress = await _suite.loadProgress.execute(mode);
    return this;
  }

  // --- THEN ---

  void thenTheResumedGameMatchesTheGameBeforeRestart() {
    expect(_resumed, isNotNull, reason: 'no saved game was resumed');
    expect(_fingerprint(_resumed!.game.snapshot), _fingerprintBeforeRestart);
  }

  void thenTheResumedGameIs(HexaModes mode, {int? levelId}) {
    expect(_resumed!.game.mode, mode);
    expect(
      _resumed!.game.levelId,
      levelId == null ? isNull : LevelID(mode, levelId),
    );
  }

  void thenTheResumedClockShows(int seconds) {
    expect(_resumed!.elapsedSeconds, seconds);
  }

  void thenNothingIsResumed() {
    expect(_resumeAttempted, isTrue);
    expect(_resumed, isNull);
  }

  void thenThereIsASavedGame() => expect(_hasSavedGame, isTrue);

  void thenTheDescribedLevelHasPieces(int pieces) {
    final details = _describedLevel!.details as FitLevelDetailsDto;
    expect(details.pieces, hasLength(pieces));
  }

  void thenThereIsNoSavedGame() => expect(_hasSavedGame, isFalse);

  void thenTheTutorialShows() => expect(_tutorialShouldShow, isTrue);

  void thenTheTutorialDoesNotShow() => expect(_tutorialShouldShow, isFalse);

  void thenTheBoardHasCellsAndFilledCells(int cells, int filled) {
    expect(_started!.snapshot.board.positions, hasLength(cells));
    expect(_started!.snapshot.board.filledCells, hasLength(filled));
  }

  void thenSortStacksHoldAtMost(int chips) {
    final details = _started!.snapshot.variant.details as SortStateDetailsDto;
    expect(details.stackCapacity, chips);
  }

  void thenTheMergeGoalIs(int value, {required bool reached}) {
    final details = _currentSnapshot.variant.details as MergeStateDetailsDto;
    expect(details.targetValue, value);
    expect(details.goalReached, reached);
  }

  void thenATileSpawnsEvery(int moves) {
    final details = _started!.snapshot.variant.details as MergeStateDetailsDto;
    expect(details.spawnEvery, moves);
  }

  void thenTheTrayOffers(int pieces) {
    expect(_currentSnapshot.visiblePieces, hasLength(pieces));
  }

  void thenTheGameIsPlayingWithScore(int score) {
    expect(_currentSnapshot.outcome, GameOutcome.playing);
    expect(_currentSnapshot.score, score);
  }

  void thenTheStartIsRejected() {
    expect(_started, isNull);
    expect(_startFailure, isNotNull);
  }

  void thenTheLevelStartsAs(HexaModes mode, int id) {
    expect(_started!.mode, mode);
    expect(_started!.levelId, LevelID(mode, id));
  }

  void thenCellHoldsAStackOf(String cell, List<String> colors) {
    final value = _started!.snapshot.board.filledCells[cell]!;
    expect(value.kind, CellValueKind.stack);
    expect((value.details as StackCellDetailsDto).colors, colors);
  }

  void thenAfterTheMoveCellHoldsAStackOf(String cell, List<String> colors) {
    final value = _snapshot(_lastMove!).board.filledCells[cell];
    expect(value?.kind, CellValueKind.stack, reason: 'cell $cell is empty');
    expect((value!.details as StackCellDetailsDto).colors, colors);
  }

  /// Checks the move reported, in order, one transfer then one completion.
  void thenTheMoveReportsATransferThatCompletesAStack({
    required String from,
    required String to,
    required String color,
    required int amount,
  }) {
    final sortEvents = _lastEvents
        .where((e) => e is StackTransferredDto || e is StackCompletedDto)
        .toList();
    expect(sortEvents, hasLength(2));
    final transfer = sortEvents.first as StackTransferredDto;
    expect(
      (transfer.from, transfer.to, transfer.color, transfer.amount),
      (from, to, color, amount),
    );
    final completed = sortEvents.last as StackCompletedDto;
    expect((completed.color, completed.at), (color, to));
  }

  void thenAfterTheMoveCellIsEmpty(String cell) {
    expect(_snapshot(_lastMove!).board.filledCells[cell], isNull);
  }

  void thenTheMergeBoardHoldsTilesAfterMoves(int tiles, int moves) {
    final snapshot = _snapshot(_lastMove!);
    expect(snapshot.board.filledCells, hasLength(tiles));
    expect(snapshot.moves, moves);
  }

  void thenTheMoveIsAcceptedCoveringCells(int cells) {
    final snapshot = _snapshot(_lastMove!);
    expect(snapshot.board.filledCells, hasLength(cells));
    expect(snapshot.moves, 1);
  }

  /// Checks the slide left its origin and landed where the board shows it.
  void thenTheTurnReportsTheSlideFromItsOrigin() {
    final slides = _lastEvents.whereType<TileSlidDto>().toList();
    expect(slides, hasLength(1));
    final slide = slides.single;
    final before = _snapshotBeforeMove!.board.filledCells[_slideOrigin]!;
    expect(slide.from, _slideOrigin);
    expect(slide.value, (before.details as NumericCellDetailsDto).value);
    expect(slide.to, isNot(_slideOrigin));
    expect(_snapshot(_lastMove!).board.filledCells[slide.to], isNotNull);
  }

  void thenTheTurnReportsAPlacedPieceOf(int cells) {
    expect(
      _lastEvents.whereType<PiecePlacedDto>().map((e) => e.numberOfCells),
      [cells],
    );
  }

  /// Checks the piece covers exactly [cells] and the move counter.
  void thenThePieceCoversAfterMoves(int pieceId, Set<String> cells, int moves) {
    final snapshot = _snapshot(_lastMove!);
    final covered = {
      for (final entry in snapshot.board.filledCells.entries)
        if ((entry.value.details as NumericCellDetailsDto).value == pieceId)
          entry.key,
    };
    expect(covered, cells);
    expect(snapshot.board.filledCells, hasLength(cells.length));
    expect(snapshot.moves, moves);
  }

  void thenTheMoveIsRejectedWith(String message) {
    _lastMove!.fold(
      (error) => expect(error.message, message),
      (_) => fail('Expected the move to be rejected'),
    );
  }

  void thenTheBoardIsUnchanged() {
    expect(
      _currentSnapshot.board.filledCells.keys,
      _snapshotBeforeMove!.board.filledCells.keys,
    );
  }

  void thenTheLevelIsWonWithScore(int score) {
    final snapshot = _snapshot(_lastMove!);
    expect(snapshot.outcome, GameOutcome.victory);
    expect(snapshot.score, score);
    expect(snapshot.visiblePieces, isEmpty);
  }

  void thenTheBoardMatchesTheStart() {
    final restored = _snapshot(_lastMove!);
    expect(
      restored.board.filledCells.keys,
      _started!.snapshot.board.filledCells.keys,
    );
    expect(restored.moves, 0);
    expect(restored.canUndo, isFalse);
  }

  void thenTheUndoneMoveIsBackCoveringCells(int cells) {
    final snapshot = _snapshot(_lastMove!);
    expect(snapshot.board.filledCells, hasLength(cells));
    expect(snapshot.moves, 1);
    expect(snapshot.outcome, GameOutcome.playing);
    expect(snapshot.canUndo, isTrue);
    expect(snapshot.canRedo, isFalse);
  }

  void thenUndoIsDenied() {
    expect(_undoFailure, isA<StateError>());
  }

  void thenTheStoredProgressIsAFitRating(int stars, {int levelId = 1}) {
    final entry = _loadedProgress!.entries.single as LevelRated;
    expect(entry.levelId, LevelID(HexaModes.hexaFit, levelId));
    expect(entry.stars, stars);
  }

  void thenOnlyTheFirstLevelIsOpen() {
    expect([for (final level in _listedLevels!) level.locked], [false, true]);
    expect(_listedLevels!.any((level) => level.completed), isFalse);
  }

  void thenTheFirstLevelIsDoneWithStarsAndTheNextIsOpen(int stars) {
    final [first, second] = _listedLevels!;
    expect(first.completed, isTrue);
    expect(first.stars, stars);
    expect(second.locked, isFalse);
    expect(second.completed, isFalse);
  }

  /// The stored Merge entry holds the current run's score and highest tile.
  void thenTheStoredMergeBestIsTheCurrentRun() {
    final entry = _loadedProgress!.entries.single as ScoreEntry;
    final tiles = [
      for (final cell in _currentSnapshot.board.filledCells.values)
        if (cell.details case NumericCellDetailsDto(:final value)) value,
    ];
    expect(entry.bestTile, tiles.reduce((a, b) => a > b ? a : b));
    expect(entry.points, _currentSnapshot.score);
  }

  void thenNoProgressIsStored() {
    expect(_loadedProgress!.entries, isEmpty);
  }

  // --- Support ---

  GameSnapshotDto get _currentSnapshot =>
      _lastMove?.fold((_) => null, (s) => s) ??
      _snapshotBeforeMove ??
      _started!.snapshot;

  Future<HexaSuiteTestApi> _start(StartRunCommand<Object> command) async {
    _forgetThePreviousGame();
    try {
      _started = await _suite.startRun.execute(command);
    } catch (error) {
      _startFailure = error;
    }
    return this;
  }

  Future<HexaSuiteTestApi> _move(Object details) async {
    _snapshotBeforeMove = _currentSnapshotOrNull;
    final result = await _suite.applyMove.execute(
      ApplyMoveCommand<Object>(details: details),
    );
    _lastMove = result.map((turn) => turn.snapshot);
    _lastEvents = result.fold((_) => const [], (turn) => turn.events);
    return this;
  }

  void _forgetThePreviousGame() {
    _lastMove = null;
    _snapshotBeforeMove = null;
    _lastEvents = const [];
  }

  GameSnapshotDto? get _currentSnapshotOrNull =>
      _lastMove?.fold((_) => null, (s) => s) ??
      _snapshotBeforeMove ??
      _started?.snapshot;

  GameSnapshotDto _snapshot(Either<GameError, GameSnapshotDto> result) =>
      result.fold((error) => fail('Expected success, got $error'), (s) {
        _snapshotBeforeMove = s;
        return s;
      });

  /// Everything the player sees of a snapshot, as one comparable string.
  static String _fingerprint(GameSnapshotDto snapshot) {
    String cell(CellValueDto<Object> value) => switch (value.details) {
      final NumericCellDetailsDto d => '${d.value}',
      final ColorCellDetailsDto d => d.name,
      final StackCellDetailsDto d => d.colors.join('/'),
      final other => '$other',
    };
    final cells = snapshot.board.filledCells.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return [
      for (final entry in cells) '${entry.key}=${cell(entry.value)}',
      'score=${snapshot.score}',
      'moves=${snapshot.moves}',
      for (final piece in snapshot.visiblePieces)
        'piece=${piece.id}@${piece.anchor}:${piece.components.join(';')}'
            ':${cell(piece.value)}',
      'outcome=${snapshot.outcome}',
      'undo=${snapshot.canUndo}',
      'redo=${snapshot.canRedo}',
    ].join('|');
  }

  static Object _optionsFor(HexaModes mode) => switch (mode) {
    HexaModes.hexaMerge => const MergeOptionsDto(seed: 11, targetValue: 2048),
    _ => const LinesOptionsDto(seed: 42),
  };
}
