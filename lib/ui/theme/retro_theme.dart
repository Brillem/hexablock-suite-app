import 'package:flutter/material.dart';

import '../widgets/pixel_icon.dart';
import 'retro_palette.dart';

/// The single dark theme of the app: pixel font, square corners, hard shadows.
abstract final class RetroTheme {
  static const _border = BorderSide(
    color: RetroPalette.outline,
    width: RetroPalette.outlineWidth,
  );
  static const _square = RoundedRectangleBorder(side: _border);

  static TextStyle _pixel(double size, [Color color = RetroPalette.cream]) =>
      TextStyle(
        fontFamily: RetroPalette.fontFamily,
        fontSize: size,
        height: 1.4,
        color: color,
      );

  static TextTheme _textTheme() => TextTheme(
    displayLarge: _pixel(24),
    displayMedium: _pixel(22),
    displaySmall: _pixel(20),
    headlineLarge: _pixel(20),
    headlineMedium: _pixel(18),
    headlineSmall: _pixel(16),
    titleLarge: _pixel(16),
    titleMedium: _pixel(12),
    titleSmall: _pixel(10),
    bodyLarge: _pixel(10),
    bodyMedium: _pixel(9),
    // Long help text: the default font stays legible at small sizes.
    bodySmall: const TextStyle(
      fontSize: 12,
      height: 1.4,
      color: RetroPalette.muted,
    ),
    labelLarge: _pixel(10),
    labelMedium: _pixel(9, RetroPalette.muted),
    labelSmall: _pixel(8, RetroPalette.muted),
  );

  static ButtonStyle _buttonStyle(Color background, Color foreground) =>
      ButtonStyle(
        shape: const WidgetStatePropertyAll(_square),
        elevation: const WidgetStatePropertyAll(0),
        textStyle: WidgetStatePropertyAll(_pixel(10)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? RetroPalette.panel
              : background,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? RetroPalette.muted.withValues(alpha: 0.5)
              : foreground,
        ),
      );

  static ThemeData build() {
    const scheme = ColorScheme.dark(
      primary: RetroPalette.gold,
      onPrimary: RetroPalette.outline,
      secondary: RetroPalette.blue,
      onSecondary: RetroPalette.cream,
      tertiary: RetroPalette.mint,
      error: RetroPalette.red,
      onError: RetroPalette.cream,
      surface: RetroPalette.background,
      onSurface: RetroPalette.cream,
      onSurfaceVariant: RetroPalette.muted,
      surfaceContainerLow: RetroPalette.panel,
      surfaceContainerHigh: RetroPalette.panelLight,
      outline: RetroPalette.outline,
    );
    final text = _textTheme();
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: RetroPalette.background,
      textTheme: text,
      splashFactory: NoSplash.splashFactory,
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) =>
            const PixelIcon(Icons.chevron_left_rounded),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: RetroPalette.panel,
        foregroundColor: RetroPalette.cream,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: const Border(bottom: _border),
        titleTextStyle: _pixel(12, RetroPalette.gold),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: RetroPalette.panel,
        elevation: 0,
        shape: _square,
        shadowColor: RetroPalette.shadow,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: RetroPalette.red,
        contentTextStyle: _pixel(9),
        shape: _square,
        elevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: _buttonStyle(RetroPalette.gold, RetroPalette.outline),
      ),
      textButtonTheme: TextButtonThemeData(
        style: _buttonStyle(Colors.transparent, RetroPalette.cream),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(_square),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? RetroPalette.muted.withValues(alpha: 0.4)
                : RetroPalette.cream,
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? RetroPalette.panel
                : RetroPalette.panelLight,
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: RetroPalette.gold,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: const BoxDecoration(
          color: RetroPalette.outline,
          border: Border.fromBorderSide(BorderSide(color: RetroPalette.muted)),
        ),
        textStyle: _pixel(8),
      ),
    );
  }
}
