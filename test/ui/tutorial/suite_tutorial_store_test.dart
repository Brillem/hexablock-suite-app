import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/repositories/in_memory_progress_repository.dart';
import 'package:hexablock_suite/adapters/tutorials/in_memory_tutorial_store.dart';
import 'package:hexablock_suite/infrastructure/hexa_suite_composition.dart';
import 'package:hexablock_suite/ui/tutorial/suite_tutorial_store.dart';

import '../../_support/fakes/in_memory_level_file_source.dart';
import '../../_support/mothers/level_file_mother.dart';

void main() {
  HexaSuiteComposition compose(InMemoryTutorialStore tutorials) =>
      HexaSuiteComposition(
        levelFiles: InMemoryLevelFileSource(
          levels: const {},
          indexFile: LevelFileMother.index(),
        ),
        progress: InMemoryProgressRepository(),
        tutorials: tutorials,
      );

  test('should_remember_a_seen_tutorial_in_the_suite_storage', () async {
    // Arrange
    final tutorials = InMemoryTutorialStore();
    await SuiteTutorialStore(compose(tutorials)).markSeen('lines');

    // Act
    final seen = await SuiteTutorialStore(compose(tutorials)).hasSeen('lines');

    // Assert
    expect(seen, isTrue);
  });

  test('should_report_an_unseen_tutorial_as_not_seen', () async {
    // Act
    final seen = await SuiteTutorialStore(compose(InMemoryTutorialStore()))
        .hasSeen('merge');

    // Assert
    expect(seen, isFalse);
  });
}
