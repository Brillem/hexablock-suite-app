import '../../events/game_event.dart';
import '../../rules/i_score_policy.dart';
import 'fit_context.dart';

/// Rates moves and time against three thresholds each (10 to 100 points).
///
/// The delta brings the current score to the current rating, so
/// `currentScore` always equals the rating of the context.
final class FitScorePolicy implements IScorePolicy<FitContext> {
  FitScorePolicy({
    required List<int> maxMoves,
    required List<int> maxTimeSeconds,
  }) : _maxMoves = List.unmodifiable(maxMoves),
       _maxTimeSeconds = List.unmodifiable(maxTimeSeconds);

  static const _points = [50, 35, 20];
  static const _fallbackPoints = 5;

  final List<int> _maxMoves;
  final List<int> _maxTimeSeconds;

  @override
  int calculateScoreDelta(FitContext context, List<GameEvent> events) =>
      rate(context) - context.currentScore;

  /// The rating of [context]: moves points plus time points.
  int rate(FitContext context) =>
      _pointsFor(context.moves, _maxMoves) +
      _pointsFor(context.elapsedTime, _maxTimeSeconds);

  int _pointsFor(int value, List<int> thresholds) {
    for (var i = 0; i < thresholds.length && i < _points.length; i++) {
      if (value <= thresholds[i]) return _points[i];
    }
    return _fallbackPoints;
  }
}
