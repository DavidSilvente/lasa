import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/features/reading_card/data/demo_session_catalog.dart';
import 'package:lasa/features/reading_card/domain/reading_session.dart';
import 'package:lasa/features/reading_card/presentation/reading_achievement_card.dart';

void main() {
  final session = ReadingSession(
    bookTitle: 'Cien años de soledad',
    duration: 45,
    pagesRead: 23,
    completedAt: _fixedDate,
    streakDays: 5,
  );

  group('ReadingAchievementCard', () {
    testWidgets('renders inside a RepaintBoundary', (tester) async {
      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReadingAchievementCard(
              boundaryKey: boundaryKey,
              session: session,
            ),
          ),
        ),
      );

      final repaintBoundary = tester.widget<RepaintBoundary>(
        find.byWidgetPredicate(
          (widget) =>
              widget is RepaintBoundary &&
              widget.child is SizedBox &&
              (widget.child as SizedBox).width == 360 &&
              (widget.child as SizedBox).height == 450,
        ),
      );
      expect(repaintBoundary.key, same(boundaryKey));
    });

    testWidgets('displays book title, duration, pages, date and streak', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ReadingAchievementCard(session: session)),
        ),
      );

      expect(find.text('Cien años de soledad'), findsOneWidget);
      expect(find.text('45'), findsOneWidget);
      expect(find.text('23'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('15 jun 2024'), findsOneWidget);
    });

    testWidgets('uses a fixed 360x450 logical canvas', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ReadingAchievementCard(session: session)),
        ),
      );

      final sizedBox = tester.widget<SizedBox>(find.byType(SizedBox).first);
      expect(sizedBox.width, 360);
      expect(sizedBox.height, 450);
    });

    testWidgets('includes a discreet Lasa watermark', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ReadingAchievementCard(session: session)),
        ),
      );

      expect(find.text('Lasa'), findsOneWidget);
    });

    testWidgets('long title does not overflow on fixed canvas', (tester) async {
      final longSession = ReadingSession(
        bookTitle: 'Crónica de una muerte anunciada y otros relatos',
        duration: 30,
        pagesRead: 14,
        completedAt: _fixedDate,
        streakDays: 4,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ReadingAchievementCard(session: longSession)),
        ),
      );

      expect(
        find.text('Crónica de una muerte anunciada y otros relatos'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('duration and pages share visual weight', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ReadingAchievementCard(session: session)),
        ),
      );

      expect(find.text('min'), findsOneWidget);
      expect(find.text('páginas'), findsOneWidget);
    });

    testWidgets('all three demo sessions render without overflow', (
      tester,
    ) async {
      final catalog = DemoSessionCatalog();

      for (final demoSession in catalog.allSessions) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: ReadingAchievementCard(session: demoSession)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(demoSession.bookTitle), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });
}

final DateTime _fixedDate = DateTime(2024, 6, 15, 18, 30);
