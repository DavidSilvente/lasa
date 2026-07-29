import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/core/theme/lasa_theme.dart';

void main() {
  group('LasaTheme', () {
    test('light theme uses Material 3 with MVP palette and brightness', () {
      final theme = LasaTheme.light();

      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, const Color(0xFFFDF8F3));
      expect(theme.colorScheme.primary, isNot(equals(Colors.deepPurple)));
    });

    test('light theme defines typography and filled button style', () {
      final theme = LasaTheme.light();

      expect(theme.textTheme.bodyMedium, isNotNull);
      expect(theme.textTheme.displayMedium, isNotNull);
      expect(theme.filledButtonTheme.style, isNotNull);
    });
  });
}
