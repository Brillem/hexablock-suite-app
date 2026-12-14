import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'quiet_audio_player.dart';

/// A track that plays in a loop and can be paused and resumed.
abstract interface class LoopingTrack {
  Future<void> play();
  Future<void> pause();
  Future<void> resume();
  Future<void> dispose();
}

/// Plays the background loop while the app is in the foreground and sound is
/// on. It shares the mute toggle with the sound effects, so one switch
/// silences everything.
final class BackgroundMusic {
  BackgroundMusic(this._track, this._muted);

  final LoopingTrack _track;
  final ValueListenable<bool> _muted;
  bool _started = false;
  bool _foreground = true;
  bool _playing = false;
  bool _hasPlayed = false;

  void start() {
    if (_started) return;
    _started = true;
    _muted.addListener(_sync);
    _sync();
  }

  /// Call when the app moves between the foreground and the background.
  void setForeground(bool foreground) {
    _foreground = foreground;
    _sync();
  }

  void _sync() {
    final shouldPlay = _started && _foreground && !_muted.value;
    if (shouldPlay == _playing) return;
    _playing = shouldPlay;
    if (!shouldPlay) {
      _track.pause();
    } else if (_hasPlayed) {
      _track.resume();
    } else {
      _hasPlayed = true;
      _track.play();
    }
  }

  Future<void> dispose() async {
    if (_started) _muted.removeListener(_sync);
    await _track.dispose();
  }
}

/// The bundled chiptune loop, played with `audioplayers`. It never throws: a
/// missing plugin or asset only logs, so the game keeps working in silence.
final class AssetLoopingTrack implements LoopingTrack {
  AssetLoopingTrack({this.path = 'music/loop.wav', this.volume = 0.35});

  final String path;
  final double volume;
  AudioPlayer? _player;

  AudioPlayer get _audio => _player ??= createQuietAudioPlayer();

  @override
  Future<void> play() => _guard('play', () async {
    await _audio.setReleaseMode(ReleaseMode.loop);
    await _audio.setVolume(volume);
    await _audio.play(AssetSource(path));
  });

  @override
  Future<void> pause() => _guard('pause', () => _audio.pause());

  @override
  Future<void> resume() => _guard('resume', () => _audio.resume());

  @override
  Future<void> dispose() => _guard('dispose', () async {
    await _player?.dispose();
    _player = null;
  });

  Future<void> _guard(String action, Future<void> Function() body) async {
    try {
      await body();
    } catch (error) {
      debugPrint('[music] $action failed: $error');
    }
  }
}
