import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/features/landing/domain/shared_card_context.dart';

void main() {
  group('SharedCardContext', () {
    test('value object stores valid fields', () {
      final context = SharedCardContext(
        title: 'El Quijote',
        progress: 42,
        sharer: 'Ana',
      );

      expect(context.title, 'El Quijote');
      expect(context.progress, 42);
      expect(context.sharer, 'Ana');
    });

    test('rejects empty title with ArgumentError', () {
      expect(
        () => SharedCardContext(title: '', progress: 50, sharer: 'Ana'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rejects empty sharer with ArgumentError', () {
      expect(
        () => SharedCardContext(title: 'Book', progress: 50, sharer: ''),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rejects progress below 0 with RangeError', () {
      expect(
        () => SharedCardContext(title: 'Book', progress: -1, sharer: 'Ana'),
        throwsA(isA<RangeError>()),
      );
    });

    test('rejects progress above 100 with RangeError', () {
      expect(
        () => SharedCardContext(title: 'Book', progress: 101, sharer: 'Ana'),
        throwsA(isA<RangeError>()),
      );
    });

    test('fallback factory returns deterministic placeholder', () {
      final fallback = SharedCardContext.fallback();

      expect(fallback.title, isNotEmpty);
      expect(fallback.progress, 0);
      expect(fallback.sharer, isNotEmpty);
    });

    test('objects with identical fields are equal', () {
      final a = SharedCardContext(title: 'Book', progress: 50, sharer: 'Ana');
      final b = SharedCardContext(title: 'Book', progress: 50, sharer: 'Ana');

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test(
      'invalid direct construction throws in production semantics, not only assert',
      () {
        // Assertions are enabled in debug test runs; ArgumentError/RangeError
        // are thrown regardless of build mode, so invariants hold in release.
        expect(
          () => SharedCardContext(title: '', progress: 50, sharer: 'Ana'),
          throwsA(isA<ArgumentError>()),
        );
        expect(
          () => SharedCardContext(title: 'Book', progress: 101, sharer: 'Ana'),
          throwsA(isA<RangeError>()),
        );
      },
    );
  });
}
