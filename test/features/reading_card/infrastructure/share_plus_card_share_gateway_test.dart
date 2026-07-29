import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

import 'package:lasa/features/reading_card/infrastructure/share_plus_card_share_gateway.dart';

void main() {
  group('SharePlusCardShareGateway', () {
    late FakeSharePlatform fakePlatform;
    late SharePlus sharePlus;
    late SharePlusCardShareGateway gateway;

    setUp(() {
      fakePlatform = FakeSharePlatform(
        resultToReturn: const ShareResult('', ShareResultStatus.success),
      );
      sharePlus = SharePlus.custom(fakePlatform);
      gateway = SharePlusCardShareGateway(sharePlus: sharePlus);
    });

    test('shares PNG bytes with image/png mime type and origin', () async {
      final bytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);
      final origin = Rect.fromLTWH(10, 20, 30, 40);

      await gateway.sharePng(bytes, origin);

      expect(fakePlatform.lastParams, isNotNull);
      expect(fakePlatform.lastParams!.files, hasLength(1));
      expect(fakePlatform.lastParams!.files!.first.mimeType, 'image/png');
      expect(fakePlatform.lastParams!.sharePositionOrigin, origin);
      expect(fakePlatform.lastParams!.fileNameOverrides, ['lasa_card.png']);
    });

    test('passes provided bytes and origin to share_plus', () async {
      final bytes = Uint8List.fromList([1, 2, 3, 4, 5]);
      final origin = Rect.fromLTWH(100, 200, 300, 400);

      await gateway.sharePng(bytes, origin);

      final file = fakePlatform.lastParams!.files!.first;
      expect(await file.readAsBytes(), bytes);
      expect(fakePlatform.lastParams!.sharePositionOrigin, origin);
    });

    test(
      'throws CardShareException when native share is unavailable',
      () async {
        fakePlatform.resultToReturn = ShareResult.unavailable;
        final bytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);
        final origin = Rect.fromLTWH(10, 20, 30, 40);

        expect(
          () => gateway.sharePng(bytes, origin),
          throwsA(
            isA<CardShareException>().having(
              (e) => e.message,
              'message',
              contains('unavailable'),
            ),
          ),
        );
      },
    );

    test('throws CardShareException when share_plus throws', () async {
      fakePlatform.exceptionToThrow = Exception('platform channel failed');
      final bytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);
      final origin = Rect.fromLTWH(10, 20, 30, 40);

      expect(
        () => gateway.sharePng(bytes, origin),
        throwsA(
          isA<CardShareException>().having(
            (e) => e.message,
            'message',
            contains('platform channel failed'),
          ),
        ),
      );
    });
  });
}

class FakeSharePlatform implements SharePlatform {
  FakeSharePlatform({this.resultToReturn, this.exceptionToThrow});

  ShareResult? resultToReturn;
  Object? exceptionToThrow;
  ShareParams? lastParams;

  @override
  Future<ShareResult> share(ShareParams params) async {
    lastParams = params;
    if (exceptionToThrow != null) throw exceptionToThrow!;
    return resultToReturn ?? ShareResult.unavailable;
  }
}
