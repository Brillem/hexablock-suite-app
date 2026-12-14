import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/core/either.dart';
import 'package:hexablock_suite/domain/core/game_error.dart';
import 'package:hexablock_suite/domain/engine/game_engine.dart';
import 'package:hexablock_suite/domain/engine/history.dart';
import 'package:hexablock_suite/domain/game/game_outcome.dart';
import 'package:hexablock_suite/domain/game/turn_step_result.dart';

import '../fakes/fake_variant.dart';

/// Testing API that drives [GameEngine] with the fake variant, whose cell
/// type no production game uses, and inspects the confirmed context.
final class GameEngineTestApi {
  late GameEngine<FakeToken, FakeContext, FakeResult, PlaceToken> _engine;
  Either<GameError, Object?>? _lastAction;
  TurnStepResult<FakeContext>? _lastTurn;

  // --- GIVEN ---

  GameEngineTestApi givenAnEmptyBoard({required int slots}) {
    _engine = GameEngine<FakeToken, FakeContext, FakeResult, PlaceToken>(
      rules: FakeVariant.rules(),
      initialContext: FakeVariant.emptyContext(slots: slots),
      history: History<FakeContext>(),
    );
    return this;
  }

  GameEngineTestApi givenATokenOn(int slot, {required int charge}) {
    _expectAccepted(_engine.applyMovement(_move(slot, charge)));
    return this;
  }

  GameEngineTestApi givenAPausedGame() {
    expect(_engine.pauseGame(), isTrue, reason: 'The game should pause');
    return this;
  }

  // --- WHEN ---

  GameEngineTestApi whenPlacingAToken(int slot, {required int charge}) {
    final result = _engine.applyMovement(_move(slot, charge));
    _lastAction = result;
    _lastTurn = result.fold((_) => null, (turn) => turn);
    return this;
  }

  GameEngineTestApi whenTheLastMoveIsUndone() {
    _lastAction = _engine.undo();
    return this;
  }

  GameEngineTestApi whenTheUndoneMoveIsRedone() {
    _lastAction = _engine.redo();
    return this;
  }

  GameEngineTestApi whenTheGameResumes() {
    expect(_engine.resumeGame(), isTrue, reason: 'The game should resume');
    return this;
  }

  GameEngineTestApi whenTheTokenOfAReturnedCopyIsRecharged(
    int slot, {
    required int charge,
  }) {
    _engine.currentContext.board.getValue(FakeVariant.slot(slot))!.charge =
        charge;
    return this;
  }

  // --- THEN ---

  GameEngineTestApi thenTheActionIsAccepted() {
    _expectAccepted(_lastAction!);
    return this;
  }

  GameEngineTestApi thenTheActionIsRejectedWith(String message) {
    expect(_lastAction!.fold((error) => error.message, (_) => null), message);
    return this;
  }

  GameEngineTestApi thenTheTurnReportsATokenOn(
    int slot, {
    required int charge,
  }) {
    final placed = _lastTurn!.events.whereType<TokenPlaced>().single;
    expect(placed.slot, FakeVariant.slot(slot));
    expect(placed.charge, charge);
    return this;
  }

  GameEngineTestApi thenSlotHoldsAToken(int slot, {required int charge}) {
    final token = _engine.currentContext.board.getValue(FakeVariant.slot(slot));
    expect(token?.charge, charge);
    return this;
  }

  GameEngineTestApi thenSlotIsEmpty(int slot) {
    expect(_engine.currentContext.board.getValue(FakeVariant.slot(slot)), null);
    return this;
  }

  GameEngineTestApi thenTheScoreIs(int expected) {
    expect(_engine.currentContext.currentScore, expected);
    return this;
  }

  GameEngineTestApi thenTheMoveCountIs(int expected) {
    expect(_engine.currentContext.moves, expected);
    return this;
  }

  GameEngineTestApi thenTheGameIs(GameOutcome expected) {
    expect(_engine.outcome, expected);
    return this;
  }

  GameEngineTestApi thenTheEndResultIs(FakeResult expected) {
    expect(_engine.getEndGameResult().fold((_) => null, (r) => r), expected);
    return this;
  }

  GameEngineTestApi thenThereIsNoEndResultBecause(String message) {
    final error = _engine.getEndGameResult().fold((e) => e.message, (_) => '');
    expect(error, message);
    return this;
  }

  // --- HELPERS ---

  PlaceToken _move(int slot, int charge) =>
      PlaceToken(FakeVariant.slot(slot), charge);

  void _expectAccepted(Either<GameError, Object?> result) => result.fold(
    (error) => fail('Expected the action to be accepted: ${error.message}'),
    (_) {},
  );
}
