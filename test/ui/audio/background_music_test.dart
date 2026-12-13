import 'package:flutter_test/flutter_test.dart';

import '../../_support/apis/background_music_test_api.dart';

void main() {
  group('BackgroundMusic', () {
    test('should_play_the_loop_when_started_with_sound_on', () async {
      // Arrange
      final api = BackgroundMusicTestApi();
      addTearDown(api.dispose);

      // Act
      api.whenTheMusicStarts();

      // Assert
      api
        ..thenTheTrackReceived(['play'])
        ..thenTheTrackIsPlaying(true);
    });

    test('should_stay_silent_when_started_muted_until_sound_is_on', () async {
      // Arrange
      final api = BackgroundMusicTestApi()..givenSoundIsMuted();
      addTearDown(api.dispose);

      // Act
      api.whenTheMusicStarts();
      api.thenTheTrackReceived([]);
      api.whenSoundIsUnmuted();

      // Assert
      api
        ..thenTheTrackReceived(['play'])
        ..thenTheTrackIsPlaying(true);
    });

    test('should_pause_when_muted_and_resume_when_unmuted', () async {
      // Arrange
      final api = BackgroundMusicTestApi()..whenTheMusicStarts();
      addTearDown(api.dispose);

      // Act
      api.whenSoundIsMuted();
      api.thenTheTrackIsPlaying(false);
      api.whenSoundIsUnmuted();

      // Assert
      api
        ..thenTheTrackReceived(['play', 'pause', 'resume'])
        ..thenTheTrackIsPlaying(true);
    });

    test(
      'should_pause_in_the_background_and_resume_in_the_foreground',
      () async {
        // Arrange
        final api = BackgroundMusicTestApi()..whenTheMusicStarts();
        addTearDown(api.dispose);

        // Act
        api.whenTheAppGoesToTheBackground();
        api.thenTheTrackIsPlaying(false);
        api.whenTheAppReturnsToTheForeground();

        // Assert
        api
          ..thenTheTrackReceived(['play', 'pause', 'resume'])
          ..thenTheTrackIsPlaying(true);
      },
    );

    test('should_stay_paused_when_returning_to_the_foreground_muted', () async {
      // Arrange
      final api = BackgroundMusicTestApi()..whenTheMusicStarts();
      addTearDown(api.dispose);

      // Act
      api
        ..whenTheAppGoesToTheBackground()
        ..whenSoundIsMuted()
        ..whenTheAppReturnsToTheForeground();

      // Assert
      api
        ..thenTheTrackReceived(['play', 'pause'])
        ..thenTheTrackIsPlaying(false);
    });
  });
}
