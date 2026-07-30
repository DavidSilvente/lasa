import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/features/landing/application/store_destination_resolver.dart';

void main() {
  group('StoreDestinationResolver', () {
    const resolver = StoreDestinationResolver(
      appStoreUrl: 'https://apps.apple.com/app/lasa',
      playStoreUrl: 'https://play.google.com/store/apps/details?id=app.lasa',
    );

    test('iOS resolves to App Store as primary with no alternate', () {
      final choice = resolver.resolve(TargetPlatform.iOS);

      expect(choice.primaryUrl, 'https://apps.apple.com/app/lasa');
      expect(choice.alternateUrl, isNull);
    });

    test('Android resolves to Play Store as primary with no alternate', () {
      final choice = resolver.resolve(TargetPlatform.android);

      expect(
        choice.primaryUrl,
        'https://play.google.com/store/apps/details?id=app.lasa',
      );
      expect(choice.alternateUrl, isNull);
    });

    test(
      'ambiguous platform resolves to App Store primary and Play Store alternate',
      () {
        final choice = resolver.resolve(TargetPlatform.linux);

        expect(choice.primaryUrl, 'https://apps.apple.com/app/lasa');
        expect(
          choice.alternateUrl,
          'https://play.google.com/store/apps/details?id=app.lasa',
        );
      },
    );

    test('macOS is treated as ambiguous with both stores visible', () {
      final choice = resolver.resolve(TargetPlatform.macOS);

      expect(choice.primaryUrl, 'https://apps.apple.com/app/lasa');
      expect(
        choice.alternateUrl,
        'https://play.google.com/store/apps/details?id=app.lasa',
      );
    });

    test('Windows is treated as ambiguous with both stores visible', () {
      final choice = resolver.resolve(TargetPlatform.windows);

      expect(choice.primaryUrl, 'https://apps.apple.com/app/lasa');
      expect(
        choice.alternateUrl,
        'https://play.google.com/store/apps/details?id=app.lasa',
      );
    });

    test('Fuchsia is treated as ambiguous with both stores visible', () {
      final choice = resolver.resolve(TargetPlatform.fuchsia);

      expect(choice.primaryUrl, 'https://apps.apple.com/app/lasa');
      expect(
        choice.alternateUrl,
        'https://play.google.com/store/apps/details?id=app.lasa',
      );
    });

    test('StoreChoice equality compares primary and alternate URLs', () {
      final a = resolver.resolve(TargetPlatform.iOS);
      final b = resolver.resolve(TargetPlatform.iOS);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });
  });
}
