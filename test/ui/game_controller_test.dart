import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/repositories/in_memory_progress_repository.dart';
import 'package:hexablock_suite/adapters/saved_games/in_memory_saved_game_store.dart';
import 'package:hexablock_suite/application/dtos/command_dtos.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';
import 'package:hexablock_suite/domain/game/level_id.dart';
import 'package:hexablock_suite/infrastructure/hexa_suite_composition.dart';
import 'package:hexablock_suite/ui/game/game_controller.dart';

import '../_support/fakes/fixed_elapsed_time.dart';
import '../_support/fakes/in_memory_level_file_source.dart';
import '../_support/mothers/level_file_mother.dart';

void main() {
  const domino = LevelID(HexaModes.hexaFit, LevelFileMother.fitDominoLevelId);
  const twoDomino = LevelID(
    HexaModes.hexaFit,
    LevelFileMother.fitTwoDominoLevelId,
  );
  late FixedElapsedTime clock;
  late HexaSuiteComposition suite;

  setUp(() {
    clock = FixedElapsedTime(0);
    suite = HexaSuiteComposition(
      levelFiles: InMemoryLevelFileSource(
        levels: {
          domino: LevelFileMother.fitDominoLevel(),
          twoDomino: LevelFileMother.fitTwoDominoLevel(),
        },
        indexFile: LevelFileMother.index(),
      ),
      progress: InMemoryProgressRepository(),
      savedGames: InMemorySavedGameStore(),
      elapsedTime: clock,
    );
  });

  GameController merge(int seed) => GameController(
    suite,
    (suite) => suite.startRun.execute(
      StartRunCommand<Object>(
        mode: HexaModes.hexaMerge,
        options: MergeOptionsDto(seed: seed, targetValue: 2048),
      ),
    ),
    resumes: HexaModes.hexaMerge,
  );

  GameController fit(LevelID level) => GameController(
    suite,
    (suite) => suite.startLevel.execute(StartLevelCommand(levelId: level)),
    resumes: HexaModes.hexaFit,
    level: level,
  );

  const directions = ['1,0', '-1,0', '0,1', '0,-1', '1,-1', '-1,1'];

  /// Makes the first accepted move, so the game gets saved.
  Future<void> moveOnce(GameController controller) async {
    final snapshot = controller.snapshot!;
    final candidates = <Object>[
      for (final origin in snapshot.board.filledCells.keys)
        for (final direction in directions)
          SlideTileDto(origin: origin, direction: direction),
      for (final piece in snapshot.visiblePieces)
        for (final anchor in snapshot.board.positions)
          for (var rotation = 0; rotation < 6; rotation++)
            PlaceFitPieceDto(
              pieceId: piece.id,
              anchor: anchor,
              rotationSteps: rotation,
            ),
    ];
    for (final details in candidates) {
      if (await controller.move(details) == null) return;
    }
    fail('No move was accepted');
  }

  test('should_continue_the_saved_game_of_its_mode_when_it_starts', () async {
    // Arrange
    final first = merge(1);
    await first.start();
    await moveOnce(first);

    // Act
    final second = merge(2);
    await second.start();

    // Assert
    expect(
      second.snapshot!.board.filledCells.keys,
      first.snapshot!.board.filledCells.keys,
    );
  });

  test('should_start_a_new_game_when_it_restarts', () async {
    // Arrange
    final first = merge(1);
    await first.start();
    await moveOnce(first);
    final second = merge(2);
    await second.start();

    // Act
    await second.start(fresh: true);

    // Assert
    expect(
      second.snapshot!.board.filledCells.keys,
      isNot(first.snapshot!.board.filledCells.keys),
    );
  });

  test('should_report_the_saved_clock_seconds_when_it_resumes', () async {
    // Arrange
    final first = fit(twoDomino);
    await first.start();
    await moveOnce(first);
    clock.seconds = 42;
    await first.checkpoint();

    // Act
    final resumed = fit(twoDomino);
    await resumed.start();

    // Assert
    expect(resumed.resumedSeconds, 42);
  });

  test('should_start_its_own_level_when_another_level_was_saved', () async {
    // Arrange
    final first = fit(twoDomino);
    await first.start();
    await moveOnce(first);

    // Act
    final other = fit(domino);
    await other.start();

    // Assert
    expect(other.resumedSeconds, isNull);
    expect(other.snapshot!.moves, 0);
  });
}
