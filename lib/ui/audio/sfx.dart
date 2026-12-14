import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'quiet_audio_player.dart';

/// One chiptune effect per bundled WAV in `assets/sfx/`.
enum Sfx { tap, place, slide, merge, line, stack, chip, error, win, lose }

/// Plays the effects with low latency. It never throws: a missing plugin or
/// asset only logs, so the game keeps working without sound.
class SfxService {
  SfxService();

  final Map<Sfx, AudioPlayer> _players = {};

  /// Whether sound is off; the app bar toggle is bound to it.
  final ValueNotifier<bool> muted = ValueNotifier<bool>(false);

  void toggleMute() => muted.value = !muted.value;

  /// Loads every effect ahead of its first play.
  Future<void> preload() async {
    for (final sfx in Sfx.values) {
      try {
        await _playerFor(sfx).setSource(AssetSource(_path(sfx)));
      } catch (error) {
        debugPrint('[sfx] preload ${sfx.name} failed: $error');
      }
    }
  }

  /// Plays [sfx] from the start; [rate] shifts its pitch and speed.
  Future<void> play(Sfx sfx, {double rate = 1.0}) async {
    if (muted.value) return;
    if (kDebugMode) debugPrint('[sfx] play ${sfx.name}');
    try {
      final player = _playerFor(sfx);
      await player.stop();
      await player.setPlaybackRate(rate);
      await player.play(AssetSource(_path(sfx)));
    } catch (error) {
      debugPrint('[sfx] play ${sfx.name} failed: $error');
    }
  }

  AudioPlayer _playerFor(Sfx sfx) => _players.putIfAbsent(sfx, () {
    final player = createQuietAudioPlayer();
    player.setPlayerMode(PlayerMode.lowLatency).catchError((Object e) {
      debugPrint('[sfx] mode ${sfx.name} failed: $e');
    });
    player.setReleaseMode(ReleaseMode.stop).catchError((Object e) {
      debugPrint('[sfx] release ${sfx.name} failed: $e');
    });
    return player;
  });

  String _path(Sfx sfx) => 'sfx/${sfx.name}.wav';

  Future<void> dispose() async {
    for (final player in _players.values) {
      try {
        await player.dispose();
      } catch (error) {
        debugPrint('[sfx] dispose failed: $error');
      }
    }
    _players.clear();
    muted.dispose();
  }
}
