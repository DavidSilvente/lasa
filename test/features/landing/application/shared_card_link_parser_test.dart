import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/features/landing/application/shared_card_link_parser.dart';
import 'package:lasa/features/landing/domain/shared_card_context.dart';

void main() {
  group('SharedCardLinkParser', () {
    const parser = SharedCardLinkParser();

    test('parses valid params into a context', () {
      final uri = Uri.parse(
        'https://lasa.app/?title=El%20Quijote&progress=42&sharer=Ana',
      );

      final context = parser.parse(uri);

      expect(context.title, 'El Quijote');
      expect(context.progress, 42);
      expect(context.sharer, 'Ana');
    });

    test('decodes and trims encoded values', () {
      final uri = Uri.parse(
        'https://lasa.app/?title=%20%20El%20Quijote%20%20&progress=42&sharer=%20%20Ana%20%20',
      );

      final context = parser.parse(uri);

      expect(context.title, 'El Quijote');
      expect(context.sharer, 'Ana');
    });

    test('keeps literal percent values decoded by Uri.queryParameters', () {
      final uri = Uri.parse(
        'https://lasa.app/?title=100%25%20Done&progress=42&sharer=Ana',
      );

      final context = parser.parse(uri);

      expect(context.title, '100% Done');
      expect(context.progress, 42);
      expect(context.sharer, 'Ana');
    });

    test('returns fallback on malformed percent encoding', () {
      // Invalid UTF-8 percent sequence causes Uri.queryParameters to throw.
      final uri = Uri.parse(
        'https://lasa.app/?title=%C0%AF&progress=42&sharer=Ana',
      );

      final context = parser.parse(uri);

      expect(context, equals(SharedCardContext.fallback()));
    });

    test('returns fallback when title is missing', () {
      final uri = Uri.parse('https://lasa.app/?progress=42&sharer=Ana');

      final context = parser.parse(uri);

      expect(context, equals(SharedCardContext.fallback()));
    });

    test('returns fallback when progress is missing', () {
      final uri = Uri.parse('https://lasa.app/?title=El%20Quijote&sharer=Ana');

      final context = parser.parse(uri);

      expect(context, equals(SharedCardContext.fallback()));
    });

    test('returns fallback when sharer is missing', () {
      final uri = Uri.parse('https://lasa.app/?title=El%20Quijote&progress=42');

      final context = parser.parse(uri);

      expect(context, equals(SharedCardContext.fallback()));
    });

    test('returns fallback when progress is malformed', () {
      final uri = Uri.parse(
        'https://lasa.app/?title=El%20Quijote&progress=notANumber&sharer=Ana',
      );

      final context = parser.parse(uri);

      expect(context, equals(SharedCardContext.fallback()));
    });

    test('returns fallback when progress is below 0', () {
      final uri = Uri.parse(
        'https://lasa.app/?title=El%20Quijote&progress=-5&sharer=Ana',
      );

      final context = parser.parse(uri);

      expect(context, equals(SharedCardContext.fallback()));
    });

    test('returns fallback when progress is above 100', () {
      final uri = Uri.parse(
        'https://lasa.app/?title=El%20Quijote&progress=101&sharer=Ana',
      );

      final context = parser.parse(uri);

      expect(context, equals(SharedCardContext.fallback()));
    });

    test('returns fallback when title is empty after trim', () {
      final uri = Uri.parse(
        'https://lasa.app/?title=%20%20&progress=42&sharer=Ana',
      );

      final context = parser.parse(uri);

      expect(context, equals(SharedCardContext.fallback()));
    });

    test('ignores unknown query keys', () {
      final uri = Uri.parse(
        'https://lasa.app/?title=El%20Quijote&progress=42&sharer=Ana&token=secret&userId=123',
      );

      final context = parser.parse(uri);

      expect(context.title, 'El Quijote');
      expect(context.progress, 42);
      expect(context.sharer, 'Ana');
    });

    test('returns fallback when all params are empty', () {
      final context = parser.parse(Uri.parse('https://lasa.app/'));

      expect(context, equals(SharedCardContext.fallback()));
    });
  });
}
