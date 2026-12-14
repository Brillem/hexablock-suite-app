import 'package:audioplayers/audioplayers.dart';

/// Creates an [AudioPlayer] that does not track its playback position.
///
/// By default `audioplayers` asks for a new frame on every vsync while a sound
/// plays, only to publish the position. The game never reads it, and on the
/// web each of those frames composites the whole screen again, so the looping
/// music alone kept the app rendering at 60 fps on every screen.
AudioPlayer createQuietAudioPlayer() => AudioPlayer()..positionUpdater = null;
