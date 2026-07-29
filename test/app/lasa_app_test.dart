import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/app/lasa_app.dart';
import 'package:lasa/core/theme/lasa_theme.dart';
import 'package:lasa/features/reading_card/data/demo_session_catalog.dart';
import 'package:lasa/features/reading_card/presentation/reading_achievement_card.dart';
import 'package:lasa/features/reading_card/presentation/reading_card_screen.dart';
import 'package:provider/provider.dart';

void main() {
  group('LasaApp', () {
    testWidgets('boots with Lasa light theme and a single home route', (
      tester,
    ) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<DemoSessionCatalog>.value(value: DemoSessionCatalog()),
          ],
          child: const LasaApp(),
        ),
      );

      expect(find.byType(MaterialApp), findsOneWidget);
      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.theme, LasaTheme.light());
      expect(materialApp.home, isA<ReadingCardScreen>());
      expect(materialApp.routes?.isEmpty ?? true, isTrue);
      expect(materialApp.onGenerateRoute, isNull);
    });

    testWidgets('home renders the reading achievement card', (tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<DemoSessionCatalog>.value(value: DemoSessionCatalog()),
          ],
          child: const LasaApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ReadingAchievementCard), findsOneWidget);
      expect(find.byType(ReadingCardScreen), findsOneWidget);
    });
  });
}
