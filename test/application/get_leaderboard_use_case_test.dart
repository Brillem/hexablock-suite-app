import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/dtos/leaderboard_dtos.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../_support/apis/get_leaderboard_use_case_test_api.dart';
import '../_support/mothers/auth_mother.dart';
import '../_support/mothers/leaderboard_mother.dart';

void main() {
  group('GetLeaderboardUseCase', () {
    test('should_return_lines_leaderboard_page_when_valid_free_play_command_is_executed', () async {
      // Arrange
      final api = GetLeaderboardUseCaseTestApi().givenRepositoryPage(
        HexaModes.hexaLine,
        LeaderboardMother.linesPage(),
      );

      // Act
      await api.whenLeaderboardIsRequested(
        const GetLeaderboardCommand(mode: HexaModes.hexaLine),
      );

      // Assert
      api.thenSucceededWithPage(expectedGameId: 'lines', expectedItemCount: 2);
    });

    test(
      'should_return_fit_and_sort_pages_when_valid_level_id_is_provided',
      () async {
        // Arrange
        final api = GetLeaderboardUseCaseTestApi()
            .givenRepositoryPage(
              HexaModes.hexaFit,
              LeaderboardMother.fitPage(levelId: 1),
            )
            .givenRepositoryPage(
              HexaModes.hexaSort,
              LeaderboardMother.sortPage(levelId: 2),
            );

        // Act
        await api.whenLeaderboardIsRequested(
          const GetLeaderboardCommand(mode: HexaModes.hexaFit, levelId: 1),
        );
        // Assert Fit
        api.thenSucceededWithPage(
          expectedGameId: 'fit',
          expectedLevelId: 1,
          expectedItemCount: 1,
        );

        // Act Sort
        await api.whenLeaderboardIsRequested(
          const GetLeaderboardCommand(mode: HexaModes.hexaSort, levelId: 2),
        );
        // Assert Sort
        api.thenSucceededWithPage(
          expectedGameId: 'sort',
          expectedLevelId: 2,
          expectedItemCount: 1,
        );
      },
    );

    test('should_return_validation_error_without_calling_repository_when_fit_or_sort_omits_level_id', () async {
      // Arrange
      final api = GetLeaderboardUseCaseTestApi().givenRepositoryPage(
        HexaModes.hexaFit,
        LeaderboardMother.fitPage(),
      );

      // Act
      await api.whenLeaderboardIsRequested(
        const GetLeaderboardCommand(mode: HexaModes.hexaFit),
      );

      // Assert
      api.thenFailedWithValidationErrorWithoutCallingRepository();
    });

    test('should_return_validation_error_without_calling_repository_when_lines_or_merge_passes_level_id', () async {
      // Arrange
      final api = GetLeaderboardUseCaseTestApi().givenRepositoryPage(
        HexaModes.hexaMerge,
        LeaderboardMother.linesPage(),
      );

      // Act
      await api.whenLeaderboardIsRequested(
        const GetLeaderboardCommand(mode: HexaModes.hexaMerge, levelId: 1),
      );

      // Assert
      api.thenFailedWithValidationErrorWithoutCallingRepository();
    });

    test('should_return_validation_error_without_calling_repository_when_limit_or_offset_is_out_of_range', () async {
      // Arrange
      final badLimitApi = GetLeaderboardUseCaseTestApi().givenRepositoryPage(
        HexaModes.hexaLine,
        LeaderboardMother.linesPage(),
      );
      final badOffsetApi = GetLeaderboardUseCaseTestApi().givenRepositoryPage(
        HexaModes.hexaLine,
        LeaderboardMother.linesPage(),
      );

      // Act
      await badLimitApi.whenLeaderboardIsRequested(
        const GetLeaderboardCommand(mode: HexaModes.hexaLine, limit: 101),
      );
      await badOffsetApi.whenLeaderboardIsRequested(
        const GetLeaderboardCommand(mode: HexaModes.hexaLine, offset: -1),
      );

      // Assert
      badLimitApi.thenFailedWithValidationErrorWithoutCallingRepository();
      badOffsetApi.thenFailedWithValidationErrorWithoutCallingRepository();
    });

    test('should_reject_command_with_unauthenticated_exception_when_wrapped_with_auth_aspect_for_guest', () async {
      // Arrange
      final api = GetLeaderboardUseCaseTestApi()
          .givenGuestWithAuthorizationAspect()
          .givenRepositoryPage(
            HexaModes.hexaLine,
            LeaderboardMother.linesPage(),
          );

      // Act
      await api.whenLeaderboardIsRequested(
        const GetLeaderboardCommand(mode: HexaModes.hexaLine),
      );

      // Assert
      api.thenCommandWasRejectedAsUnauthenticated();
    });

    test('should_authorize_and_return_page_when_wrapped_with_auth_aspect_for_signed_in_player', () async {
      // Arrange
      final api = await GetLeaderboardUseCaseTestApi()
          .givenAuthenticatedPlayerWithAuthorizationAspect(
            AuthMother.activeSession(),
          );
      api.givenRepositoryPage(
        HexaModes.hexaLine,
        LeaderboardMother.linesPage(),
      );

      // Act
      await api.whenLeaderboardIsRequested(
        const GetLeaderboardCommand(mode: HexaModes.hexaLine),
      );

      // Assert
      api.thenSucceededWithPage(expectedGameId: 'lines', expectedItemCount: 2);
    });
  });
}
