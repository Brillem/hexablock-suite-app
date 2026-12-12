import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../../_support/apis/sqlite_saved_game_store_test_api.dart';
import '../../_support/mothers/saved_game_mother.dart';

void main() {
  group('SqliteSavedGameStore', () {
    late SqliteSavedGameStoreTestApi api;

    setUp(() {
      api = SqliteSavedGameStoreTestApi();
    });

    tearDown(() async {
      await api.dispose();
    });

    test('should_read_all_four_journals_written_by_the_team_version', () async {
      api.givenAFreshInstall();
      await api.givenJournalsWrittenByTheTeamVersion();
      await api.whenTheAppRestarts();
      for (final expected in [
        SavedGameMother.lines(),
        SavedGameMother.merge(),
        SavedGameMother.fit(),
        SavedGameMother.sort(),
      ]) {
        await api.thenTheSavedGameEquals(expected);
      }
    });

    test('should_find_no_saved_game_on_a_fresh_install', () async {
      // Arrange
      api.givenAFreshInstall();

      // Assert
      for (final mode in HexaModes.values) {
        await api.thenThereIsNoSavedGameFor(mode);
      }
    });

    test('should_store_every_start_and_step_kind_of_each_mode', () async {
      // Arrange
      api.givenAFreshInstall();

      // Act
      await api.whenAGameIsSaved(SavedGameMother.lines());
      await api.whenAGameIsSaved(SavedGameMother.merge());
      await api.whenAGameIsSaved(SavedGameMother.fit());
      await api.whenAGameIsSaved(SavedGameMother.sort());

      // Assert
      await api.thenTheSavedGameEquals(SavedGameMother.lines());
      await api.thenTheSavedGameEquals(SavedGameMother.merge());
      await api.thenTheSavedGameEquals(SavedGameMother.fit());
      await api.thenTheSavedGameEquals(SavedGameMother.sort());
    });

    test('should_replace_the_saved_game_of_the_same_mode', () async {
      // Arrange
      api.givenAFreshInstall();
      await api.givenASavedGame(SavedGameMother.lines(moves: 1));

      // Act
      await api.whenAGameIsSaved(SavedGameMother.lines(moves: 3));

      // Assert
      await api.thenTheSavedGameEquals(SavedGameMother.lines(moves: 3));
    });

    test('should_clear_only_the_given_mode', () async {
      // Arrange
      api.givenAFreshInstall();
      await api.givenASavedGame(SavedGameMother.lines());
      await api.givenASavedGame(SavedGameMother.fit());

      // Act
      await api.whenTheSavedGameIsCleared(HexaModes.hexaLine);

      // Assert
      await api.thenThereIsNoSavedGameFor(HexaModes.hexaLine);
      await api.thenTheSavedGameEquals(SavedGameMother.fit());
    });

    test('should_keep_saved_games_after_an_app_restart', () async {
      // Arrange
      api.givenAFreshInstall();
      await api.givenASavedGame(SavedGameMother.fit());

      // Act
      await api.whenTheAppRestarts();

      // Assert
      await api.thenTheSavedGameEquals(SavedGameMother.fit());
    });

    test(
      'should_read_an_unreadable_saved_game_as_none_and_remove_it',
      () async {
        // Arrange
        api.givenAFreshInstall();
        await api.givenAnUnreadableSavedGameRow(HexaModes.hexaSort);

        // Act
        await api.thenThereIsNoSavedGameFor(HexaModes.hexaSort);
        await api.whenTheAppRestarts();

        // Assert
        await api.thenThereIsNoSavedGameFor(HexaModes.hexaSort);
      },
    );
  });
}
