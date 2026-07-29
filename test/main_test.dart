import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/app/lasa_app.dart';
import 'package:lasa/core/error/error_reporter.dart';
import 'package:lasa/features/reading_card/application/card_share_coordinator.dart';
import 'package:lasa/features/reading_card/data/demo_session_catalog.dart';
import 'package:lasa/main.dart';
import 'package:provider/provider.dart';

void main() {
  group('LasaAppRoot', () {
    testWidgets('provides catalog and coordinator to LasaApp', (tester) async {
      await tester.pumpWidget(const LasaAppRoot());
      await tester.pumpAndSettle();

      expect(find.byType(LasaApp), findsOneWidget);
      expect(find.byType(MaterialApp), findsOneWidget);

      final lasaAppElement = tester.element(find.byType(LasaApp));
      final catalog = Provider.of<DemoSessionCatalog>(
        lasaAppElement,
        listen: false,
      );
      expect(catalog.allSessions.length, 3);

      final coordinator = Provider.of<CardShareCoordinator>(
        lasaAppElement,
        listen: false,
      );
      expect(coordinator, isNotNull);
      expect(coordinator.errorReporter, isA<DebugErrorReporter>());
    });

    testWidgets('uses LasaApp as the child widget', (tester) async {
      await tester.pumpWidget(const LasaAppRoot());
      await tester.pumpAndSettle();

      expect(find.byType(LasaApp), findsOneWidget);
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
