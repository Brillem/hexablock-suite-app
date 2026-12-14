import 'package:hexablock_suite/domain/board/game_board.dart';
import 'package:hexablock_suite/domain/core/either.dart';
import 'package:hexablock_suite/domain/core/game_error.dart';
import 'package:hexablock_suite/domain/events/game_event.dart';
import 'package:hexablock_suite/domain/game/game_context.dart';
import 'package:hexablock_suite/domain/game/game_outcome.dart';
import 'package:hexablock_suite/domain/game/turn_step_result.dart';
import 'package:hexablock_suite/domain/geometry/coordinate.dart';
import 'package:hexablock_suite/domain/geometry/hex_coord.dart';
import 'package:hexablock_suite/domain/rules/game_rules.dart';
import 'package:hexablock_suite/domain/rules/i_resolution_model.dart';
import 'package:hexablock_suite/domain/rules/i_score_policy.dart';
import 'package:hexablock_suite/domain/rules/movement.dart';

// A test-double variant that no production game uses. Its cells hold
// [FakeToken] values, so an engine test that runs it shows the engine needs
// no concrete variant. Rules: a token goes on an empty slot, it scores its
// charge, a full board wins and a token of [FakeVariant.overload] loses.

/// The fake cell value: a token whose charge can change in place.
final class FakeToken {
  FakeToken(this.charge);

  int charge;

  FakeToken copy() => FakeToken(charge);
}

/// The fake move: put a token of [charge] on [slot].
final class PlaceToken {
  const PlaceToken(this.slot, this.charge);

  final Coordinate slot;
  final int charge;
}

/// The fake event of a placed token.
final class TokenPlaced extends GameEvent {
  const TokenPlaced(this.slot, this.charge);

  final Coordinate slot;
  final int charge;
}

/// The fake end result.
final class FakeResult {
  const FakeResult({
    required this.outcome,
    required this.score,
    required this.moves,
  });

  final GameOutcome outcome;
  final int score;
  final int moves;

  @override
  bool operator ==(Object other) =>
      other is FakeResult &&
      other.outcome == outcome &&
      other.score == score &&
      other.moves == moves;

  @override
  int get hashCode => Object.hash(outcome, score, moves);

  @override
  String toString() => 'FakeResult($outcome, score: $score, moves: $moves)';
}

final class FakeContext
    extends GameContext<FakeToken, FakeResult, FakeContext> {
  FakeContext({required super.board, super.currentScore, super.moves});

  @override
  FakeContext clone() => FakeContext(
    board: board.clone(),
    currentScore: currentScore,
    moves: moves,
  );

  @override
  Either<GameError, FakeResult> getEndGameResult(GameOutcome outcome) =>
      Right(FakeResult(outcome: outcome, score: currentScore, moves: moves));
}

/// Accepts a token on an empty slot. A token with no charge is a dud: the
/// movement writes it and then fails, so a test can check that the engine
/// drops changes made before a failure.
final class FakeMovement
    implements Movement<FakeToken, FakeContext, PlaceToken> {
  static const dudMessage = 'The token is a dud';

  @override
  bool isValid(FakeContext context, PlaceToken move) =>
      context.board.getPositions().contains(move.slot) &&
      context.board.getValue(move.slot) == null;

  @override
  Either<GameError, TurnStepResult<FakeContext>> applyMovement(
    FakeContext context,
    PlaceToken move,
  ) {
    context.board.setValue(move.slot, FakeToken(move.charge));
    if (move.charge == 0) return const Left(GameError(dudMessage));
    return Right(
      TurnStepResult(
        context: context,
        events: [TokenPlaced(move.slot, move.charge)],
      ),
    );
  }
}

/// Changes nothing after a move and decides the outcome from the tokens.
final class FakeResolution implements IResolutionModel<FakeToken, FakeContext> {
  @override
  TurnStepResult<FakeContext> checkResolution(FakeContext context) =>
      TurnStepResult(context: context, events: const []);

  @override
  GameOutcome checkEndGame(FakeContext context) {
    final tokens = context.board
        .getPositions()
        .map(context.board.getValue)
        .toList();
    if (tokens.any((token) => (token?.charge ?? 0) >= FakeVariant.overload)) {
      return GameOutcome.defeat;
    }
    if (tokens.every((token) => token != null)) return GameOutcome.victory;
    return GameOutcome.playing;
  }
}

/// Scores the charge of every placed token.
final class FakeScorePolicy implements IScorePolicy<FakeContext> {
  @override
  int calculateScoreDelta(FakeContext context, List<GameEvent> events) =>
      events.whereType<TokenPlaced>().fold(0, (sum, e) => sum + e.charge);
}

/// Builds the fake variant's board and rules.
abstract final class FakeVariant {
  static const overload = 10;

  static Coordinate slot(int index) => HexCoord(index, 0);

  static FakeContext emptyContext({required int slots}) => FakeContext(
    board: GameBoard<FakeToken>({
      for (var index = 0; index < slots; index++) slot(index): null,
    }, copyCellValue: (token) => token.copy()),
  );

  static GameRules<FakeToken, FakeContext, PlaceToken> rules() => GameRules(
    movement: FakeMovement(),
    resolutionModel: FakeResolution(),
    scorePolicy: FakeScorePolicy(),
  );
}
