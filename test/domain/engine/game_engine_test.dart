import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/game/game_outcome.dart';

import '../../_support/apis/game_engine_test_api.dart';
import '../../_support/fakes/fake_variant.dart';

// The engine runs a fake variant with its own cell type (FakeToken). No
// production variant is imported, which shows the engine depends on none.
void main() {
  group('GameEngine with a fake cell type', () {
    group('applying a move', () {
      test('should_place_count_and_score_the_token_when_the_move_is_valid', () {
        // Given
        final api = GameEngineTestApi().givenAnEmptyBoard(slots: 3);

        // When
        api.whenPlacingAToken(0, charge: 4);

        // Then
        api
          ..thenTheActionIsAccepted()
          ..thenTheTurnReportsATokenOn(0, charge: 4)
          ..thenSlotHoldsAToken(0, charge: 4)
          ..thenTheScoreIs(4)
          ..thenTheMoveCountIs(1)
          ..thenTheGameIs(GameOutcome.playing);
      });

      test('should_reject_the_move_and_keep_the_board_when_it_is_invalid', () {
        // Given
        final api = GameEngineTestApi()
          ..givenAnEmptyBoard(slots: 3)
          ..givenATokenOn(0, charge: 4);

        // When
        api.whenPlacingAToken(0, charge: 2);

        // Then
        api
          ..thenTheActionIsRejectedWith('Invalid move')
          ..thenSlotHoldsAToken(0, charge: 4)
          ..thenTheScoreIs(4)
          ..thenTheMoveCountIs(1);
      });

      test('should_drop_partial_changes_when_the_move_fails_while_applied', () {
        // Given
        final api = GameEngineTestApi().givenAnEmptyBoard(slots: 3);

        // When
        api.whenPlacingAToken(1, charge: 0);

        // Then
        api
          ..thenTheActionIsRejectedWith(FakeMovement.dudMessage)
          ..thenSlotIsEmpty(1)
          ..thenTheScoreIs(0)
          ..thenTheMoveCountIs(0)
          ..thenTheGameIs(GameOutcome.playing);
      });
    });

    group('ending the game', () {
      test('should_return_no_result_when_the_game_has_not_ended', () {
        // Given
        final api = GameEngineTestApi().givenAnEmptyBoard(slots: 3);

        // When
        api.whenPlacingAToken(0, charge: 4);

        // Then
        api.thenThereIsNoEndResultBecause('The game has not ended');
      });

      test(
        'should_end_in_victory_with_the_result_when_the_rules_report_a_win',
        () {
          // Given
          final api = GameEngineTestApi()
            ..givenAnEmptyBoard(slots: 2)
            ..givenATokenOn(0, charge: 2);

          // When
          api.whenPlacingAToken(1, charge: 3);

          // Then
          api
            ..thenTheGameIs(GameOutcome.victory)
            ..thenTheEndResultIs(
              const FakeResult(
                outcome: GameOutcome.victory,
                score: 5,
                moves: 2,
              ),
            );
        },
      );

      test(
        'should_end_in_defeat_with_the_result_when_the_rules_report_a_loss',
        () {
          // Given
          final api = GameEngineTestApi().givenAnEmptyBoard(slots: 3);

          // When
          api.whenPlacingAToken(0, charge: FakeVariant.overload);

          // Then
          api
            ..thenTheGameIs(GameOutcome.defeat)
            ..thenTheEndResultIs(
              const FakeResult(
                outcome: GameOutcome.defeat,
                score: 10,
                moves: 1,
              ),
            );
        },
      );

      test('should_reject_moves_when_the_game_has_ended', () {
        // Given
        final api = GameEngineTestApi()
          ..givenAnEmptyBoard(slots: 3)
          ..givenATokenOn(0, charge: FakeVariant.overload);

        // When
        api.whenPlacingAToken(1, charge: 2);

        // Then
        api
          ..thenTheActionIsRejectedWith('The game does not accept moves now')
          ..thenSlotIsEmpty(1);
      });
    });

    group('undo and redo', () {
      test('should_restore_the_previous_board_score_and_moves_when_undone', () {
        // Given
        final api = GameEngineTestApi()
          ..givenAnEmptyBoard(slots: 3)
          ..givenATokenOn(0, charge: 4);

        // When
        api.whenTheLastMoveIsUndone();

        // Then
        api
          ..thenTheActionIsAccepted()
          ..thenSlotIsEmpty(0)
          ..thenTheScoreIs(0)
          ..thenTheMoveCountIs(0);
      });

      test('should_restore_the_undone_move_when_it_is_redone', () {
        // Given
        final api = GameEngineTestApi()
          ..givenAnEmptyBoard(slots: 3)
          ..givenATokenOn(0, charge: 4)
          ..whenTheLastMoveIsUndone();

        // When
        api.whenTheUndoneMoveIsRedone();

        // Then
        api
          ..thenTheActionIsAccepted()
          ..thenSlotHoldsAToken(0, charge: 4)
          ..thenTheScoreIs(4)
          ..thenTheMoveCountIs(1);
      });

      test('should_resume_playing_when_the_winning_move_is_undone', () {
        // Given
        final api = GameEngineTestApi()
          ..givenAnEmptyBoard(slots: 1)
          ..givenATokenOn(0, charge: 2);

        // When
        api.whenTheLastMoveIsUndone();

        // Then
        api
          ..thenTheGameIs(GameOutcome.playing)
          ..thenThereIsNoEndResultBecause('The game has not ended');
      });
    });

    group('pausing', () {
      test('should_reject_moves_when_the_game_is_paused', () {
        // Given
        final api = GameEngineTestApi()
          ..givenAnEmptyBoard(slots: 3)
          ..givenAPausedGame();

        // When
        api.whenPlacingAToken(0, charge: 4);

        // Then
        api
          ..thenTheActionIsRejectedWith('The game does not accept moves now')
          ..thenSlotIsEmpty(0);
      });

      test('should_accept_moves_when_the_game_resumes', () {
        // Given
        final api = GameEngineTestApi()
          ..givenAnEmptyBoard(slots: 3)
          ..givenAPausedGame()
          ..whenTheGameResumes();

        // When
        api.whenPlacingAToken(0, charge: 4);

        // Then
        api
          ..thenTheActionIsAccepted()
          ..thenSlotHoldsAToken(0, charge: 4);
      });
    });

    test('should_keep_its_context_when_a_returned_copy_is_changed', () {
      // Given
      final api = GameEngineTestApi()
        ..givenAnEmptyBoard(slots: 3)
        ..givenATokenOn(0, charge: 4);

      // When
      api.whenTheTokenOfAReturnedCopyIsRecharged(0, charge: 9);

      // Then
      api.thenSlotHoldsAToken(0, charge: 4);
    });
  });
}
