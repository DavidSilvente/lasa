import 'dart:io' as io;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/core/theme/lasa_theme.dart';
import 'package:lasa/features/reading_card/data/demo_session_catalog.dart';
import 'package:lasa/features/reading_card/presentation/reading_achievement_card.dart';

void main() {
  group('ReadingAchievementCard golden', () {
    testWidgets(
      'matches canonical baseline for first demo session',
      (tester) async {
        final session = DemoSessionCatalog().first;

        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: LasaTheme.light(),
            home: Scaffold(
              body: Center(child: ReadingAchievementCard(session: session)),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(ReadingAchievementCard),
          matchesGoldenFile('goldens/reading_achievement_card.png'),
        );
      },
      // The canonical baseline is generated on macOS; Linux rendering differs.
      skip: io.Platform.isLinux,
    );
  });
}
