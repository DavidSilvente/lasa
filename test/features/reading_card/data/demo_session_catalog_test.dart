import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/features/reading_card/data/demo_session_catalog.dart';
import 'package:lasa/features/reading_card/domain/reading_session.dart';

void main() {
  group('DemoSessionCatalog', () {
    test('returns exactly three sessions', () {
      final catalog = DemoSessionCatalog();

      expect(catalog.allSessions, hasLength(3));
    });

    test('exposes a default first session', () {
      final catalog = DemoSessionCatalog();

      expect(catalog.first, isA<ReadingSession>());
      expect(catalog.first.bookTitle, isNotEmpty);
    });

    test('sessions are Spanish demo fixtures', () {
      final catalog = DemoSessionCatalog();
      final titles = catalog.allSessions.map((s) => s.bookTitle).toList();

      expect(
        titles,
        containsAll([
          'Cien años de soledad',
          'Crónica de una muerte anunciada',
          'La sombra del viento',
        ]),
      );
    });

    test('contains a long title for overflow coverage', () {
      final catalog = DemoSessionCatalog();

      final longTitle = catalog.allSessions.firstWhere(
        (s) => s.bookTitle.length > 30,
        orElse: () => throw StateError('No long title found'),
      );

      expect(longTitle.bookTitle, isNotEmpty);
    });

    test('all sessions have positive values', () {
      final catalog = DemoSessionCatalog();

      for (final session in catalog.allSessions) {
        expect(session.duration, greaterThan(0));
        expect(session.pagesRead, greaterThan(0));
        expect(session.streakDays, greaterThanOrEqualTo(0));
      }
    });
  });
}
