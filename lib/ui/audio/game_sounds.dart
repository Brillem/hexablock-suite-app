import 'dart:math' as math;

import '../../application/dtos/event_dtos.dart';
import '../../domain/game/game_outcome.dart';
import '../game/game_controller.dart';
import 'sfx.dart';

/// Turns each change of a [GameController] into sound effects.
class GameSounds {
  GameSounds(this._sfx);

  final SfxService _sfx;
  GameOutcome _outcome = GameOutcome.playing;
  int _score = 0;
  List<GameEventDto>? _handledEvents;

  /// Call from the controller listener.
  void onChange(GameController<Object?> controller) {
    final snapshot = controller.snapshot;
    final events = controller.lastEvents;
    if (events.isNotEmpty && !identical(events, _handledEvents)) {
      _playEvents(events);
    }
    _handledEvents = events;
    if (snapshot == null) return;
    if (snapshot.score > _score && events.isNotEmpty) {
      Future<void>.delayed(
        const Duration(milliseconds: 120),
        () => _sfx.play(Sfx.chip),
      );
    }
    _score = snapshot.score;
    final outcome = snapshot.outcome;
    if (outcome != _outcome) {
      if (outcome == GameOutcome.victory) _sfx.play(Sfx.win);
      if (outcome == GameOutcome.defeat) _sfx.play(Sfx.lose);
      _outcome = outcome;
    }
  }

  void _playEvents(List<GameEventDto> events) {
    if (events.any((e) => e is StackCompletedDto)) {
      _sfx.play(Sfx.stack);
    } else if (events.any((e) => e is LineClearedDto)) {
      _sfx.play(Sfx.line);
    } else if (events.whereType<TilesMergedDto>().isNotEmpty) {
      final value = events.whereType<TilesMergedDto>().first.value;
      _sfx.play(Sfx.merge, rate: mergeRate(value));
    } else if (events.any((e) => e is PiecePlacedDto)) {
      _sfx.play(Sfx.place);
    } else if (events.any((e) => e is TileSlidDto)) {
      _sfx.play(Sfx.slide);
    }
  }

  /// Pitch rises with log2 of the merged value, clamped to 0.8..1.6.
  static double mergeRate(int value) {
    if (value < 2) return 0.8;
    final steps = math.log(value) / math.ln2;
    return (0.7 + steps * 0.07).clamp(0.8, 1.6).toDouble();
  }
}
