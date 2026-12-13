import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/ui/audio/background_music.dart';

/// Testing API for [BackgroundMusic] over a fake track that records calls.
final class BackgroundMusicTestApi {
  final _FakeLoopingTrack _track = _FakeLoopingTrack();
  final ValueNotifier<bool> _muted = ValueNotifier<bool>(false);
  late final BackgroundMusic _music = BackgroundMusic(_track, _muted);

  void givenSoundIsMuted() => _muted.value = true;

  void whenTheMusicStarts() => _music.start();

  void whenSoundIsMuted() => _muted.value = true;

  void whenSoundIsUnmuted() => _muted.value = false;

  void whenTheAppGoesToTheBackground() => _music.setForeground(false);

  void whenTheAppReturnsToTheForeground() => _music.setForeground(true);

  void thenTheTrackReceived(List<String> calls) => expect(_track.calls, calls);

  void thenTheTrackIsPlaying(bool playing) => expect(_track.playing, playing);

  Future<void> dispose() async {
    await _music.dispose();
    _muted.dispose();
  }
}

final class _FakeLoopingTrack implements LoopingTrack {
  final List<String> calls = <String>[];
  bool playing = false;

  @override
  Future<void> play() async {
    calls.add('play');
    playing = true;
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
    playing = false;
  }

  @override
  Future<void> resume() async {
    calls.add('resume');
    playing = true;
  }

  @override
  Future<void> dispose() async => calls.add('dispose');
}
