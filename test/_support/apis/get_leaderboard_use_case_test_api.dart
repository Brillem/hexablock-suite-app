import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/application/aspects/authenticated_command_authorization.dart';
import 'package:hexablock_suite/application/aspects/authorized_command_handler.dart';
import 'package:hexablock_suite/application/dtos/auth_dtos.dart';
import 'package:hexablock_suite/application/dtos/leaderboard_dtos.dart';
import 'package:hexablock_suite/application/ports/i_command_handler.dart';
import 'package:hexablock_suite/application/use_cases/get_leaderboard_use_case.dart';
import 'package:hexablock_suite/domain/core/either.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';

import '../fakes/in_memory_auth_repository.dart';
import '../fakes/in_memory_leaderboard_repository.dart';

/// Testing API driving [GetLeaderboardUseCase] optionally wrapped in
/// [AuthorizedCommandHandler] + [AuthenticatedCommandAuthorization].
final class GetLeaderboardUseCaseTestApi {
  final InMemoryLeaderboardRepository _repository =
      InMemoryLeaderboardRepository();
  final InMemoryAuthRepository _authRepository = InMemoryAuthRepository();

  bool _withAuthorizationAspect = false;
  Either<LeaderboardFailure, LeaderboardPageDto>? _result;
  Object? _thrownError;

  ICommandHandler<
    GetLeaderboardCommand,
    Either<LeaderboardFailure, LeaderboardPageDto>
  >
  _buildHandler() {
    final base = GetLeaderboardUseCase(_repository);
    return _withAuthorizationAspect
        ? AuthorizedCommandHandler(
            base,
            AuthenticatedCommandAuthorization<GetLeaderboardCommand>(
              _authRepository,
            ),
          )
        : base;
  }

  // --- GIVEN ---

  GetLeaderboardUseCaseTestApi givenRepositoryPage(
    HexaModes mode,
    LeaderboardPageDto page,
  ) {
    _repository.stubPage(mode, page);
    return this;
  }

  GetLeaderboardUseCaseTestApi givenGuestWithAuthorizationAspect() {
    _withAuthorizationAspect = true;
    _authRepository.logout();
    return this;
  }

  Future<GetLeaderboardUseCaseTestApi>
  givenAuthenticatedPlayerWithAuthorizationAspect(
    AuthSessionDto session,
  ) async {
    _withAuthorizationAspect = true;
    _authRepository.stubSuccessSession(session);
    await _authRepository.login(
      AuthCredentialsDto(username: session.username, password: 'seeded-pass'),
    );
    return this;
  }

  // --- WHEN ---

  Future<GetLeaderboardUseCaseTestApi> whenLeaderboardIsRequested(
    GetLeaderboardCommand command,
  ) async {
    _result = null;
    _thrownError = null;
    try {
      _result = await _buildHandler().execute(command);
    } catch (error) {
      _thrownError = error;
    }
    return this;
  }

  // --- THEN ---

  void thenSucceededWithPage({
    required String expectedGameId,
    required int expectedItemCount,
    int? expectedLevelId,
  }) {
    expect(_thrownError, isNull, reason: 'Unexpected error: $_thrownError');
    final page = _result!.fold(
      (failure) => fail('Expected leaderboard page, got $failure'),
      (page) => page,
    );
    expect(page.gameId, expectedGameId);
    expect(page.levelId, expectedLevelId);
    expect(page.items, hasLength(expectedItemCount));
  }

  void thenFailedWithValidationErrorWithoutCallingRepository() {
    expect(_thrownError, isNull);
    final failure = _result!.fold(
      (failure) => failure,
      (page) => fail('Expected validation failure, got $page'),
    );
    expect(failure.code, LeaderboardFailureCode.validationError);
    expect(_repository.recordedCommands, isEmpty);
  }

  void thenCommandWasRejectedAsUnauthenticated() {
    expect(_result, isNull);
    expect(_thrownError, isA<UnauthenticatedCommandException>());
    expect(_repository.recordedCommands, isEmpty);
  }
}
