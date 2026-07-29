import 'package:flutter/material.dart';

/// MVP light theme for Lasa.
///
/// A warm, reading-inspired palette that keeps the card as the hero surface.
sealed class LasaTheme {
  static const Color _seedColor = Color(0xFF6B4F4B);
  static const Color _cardBackground = Color(0xFFFDF8F3);
  static const Color _accentColor = Color(0xFFE6A75E);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _cardBackground,
      textTheme: _textTheme(colorScheme),
      filledButtonTheme: _filledButtonTheme(colorScheme),
      cardTheme: _cardTheme,
    );
  }

  static const CardThemeData _cardTheme = CardThemeData(
    color: _cardBackground,
    elevation: 0,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
  );

  static TextTheme _textTheme(ColorScheme scheme) {
    const display = TextStyle(
      fontWeight: FontWeight.w800,
      color: _seedColor,
      letterSpacing: -0.5,
    );
    const body = TextStyle(
      fontWeight: FontWeight.w400,
      color: Colors.black87,
      letterSpacing: 0.1,
    );
    const label = TextStyle(
      fontWeight: FontWeight.w600,
      color: Colors.black54,
      letterSpacing: 0.5,
    );

    return TextTheme(
      displayLarge: display.copyWith(fontSize: 56),
      displayMedium: display.copyWith(fontSize: 44),
      displaySmall: display.copyWith(fontSize: 36),
      headlineMedium: display.copyWith(fontSize: 28),
      titleLarge: body.copyWith(fontSize: 22, fontWeight: FontWeight.w700),
      bodyLarge: body.copyWith(fontSize: 16),
      bodyMedium: body.copyWith(fontSize: 14),
      labelLarge: label.copyWith(fontSize: 12),
      labelMedium: label.copyWith(fontSize: 10),
    ).apply(bodyColor: Colors.black87, displayColor: _seedColor);
  }

  static FilledButtonThemeData _filledButtonTheme(ColorScheme scheme) {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _accentColor,
        foregroundColor: Colors.white,
        minimumSize: const Size(180, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 16,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
