import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/features/reading_card/domain/reading_session.dart';

void main() {
  group('ReadingSession', () {
    test('value object stores all required fields', () {
      final session = ReadingSession(
        bookTitle: 'El Quijote',
        duration: 45,
        pagesRead: 23,
        completedAt: DateTime(2024, 6, 15, 18, 30),
        streakDays: 5,
      );

      expect(session.bookTitle, 'El Quijote');
      expect(session.duration, 45);
      expect(session.pagesRead, 23);
      expect(session.completedAt, DateTime(2024, 6, 15, 18, 30));
      expect(session.streakDays, 5);
    });

    test('objects with identical fields are equal', () {
      final a = ReadingSession(
        bookTitle: 'Cien años de soledad',
        duration: 30,
        pagesRead: 12,
        completedAt: DateTime(2024, 6, 10, 9, 0),
        streakDays: 3,
      );
      final b = ReadingSession(
        bookTitle: 'Cien años de soledad',
        duration: 30,
        pagesRead: 12,
        completedAt: DateTime(2024, 6, 10, 9, 0),
        streakDays: 3,
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('copyWith creates an independent copy', () {
      final session = ReadingSession(
        bookTitle: 'Original',
        duration: 20,
        pagesRead: 10,
        completedAt: DateTime(2024, 1, 1),
        streakDays: 1,
      );

      final updated = session.copyWith(pagesRead: 15);

      expect(updated.bookTitle, 'Original');
      expect(updated.pagesRead, 15);
      expect(session.pagesRead, 10);
      expect(updated, isNot(equals(session)));
    });
  });
}
