import 'package:flutter/painting.dart';

/// The original retro casino palette shared by the theme and the widgets.
abstract final class RetroPalette {
  static const background = Color(0xFF1A1030);
  static const panel = Color(0xFF2A1B47);
  static const panelLight = Color(0xFF3B2763);
  static const outline = Color(0xFF0A0612);

  static const feltDark = Color(0xFF0B2F25);
  static const felt = Color(0xFF0E3B2E);
  static const feltLight = Color(0xFF145C43);

  static const red = Color(0xFFE0343A);
  static const gold = Color(0xFFF2B233);
  static const blue = Color(0xFF2F7DE1);
  static const mint = Color(0xFF3FBF7F);

  static const cream = Color(0xFFF4EBD0);
  static const muted = Color(0xFFA99BC4);

  /// The hard drop shadow: no blur, about 60% black.
  static const shadow = Color(0x99000000);

  /// Font family of the pixel font declared in `pubspec.yaml`.
  static const fontFamily = 'PressStart2P';

  /// Outline width and shadow offset of every pixel panel.
  static const outlineWidth = 2.0;
  static const shadowOffset = 4.0;
}
