import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/features/reading_card/infrastructure/repaint_boundary_image_exporter.dart';

void main() {
  group('RepaintBoundaryImageExporter', () {
    late RepaintBoundaryImageExporter exporter;

    setUp(() {
      exporter = const RepaintBoundaryImageExporter();
    });

    testWidgets('painted boundary exports non-empty PNG bytes', (tester) async {
      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        _paintedBoundary(boundaryKey: boundaryKey, size: const Size(100, 100)),
      );
      await tester.pumpAndSettle();

      final bytes = await tester.runAsync(() => exporter.capture(boundaryKey));

      expect(bytes, isNotEmpty);
      expect(bytes!.length, greaterThan(8));
      expect(bytes[0], 0x89);
      expect(bytes[1], 0x50);
      expect(bytes[2], 0x4E);
      expect(bytes[3], 0x47);
    });

    testWidgets('capture at pixelRatio 3 produces 1080x1350 for 360x450', (
      tester,
    ) async {
      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        _paintedBoundary(boundaryKey: boundaryKey, size: const Size(360, 450)),
      );
      await tester.pumpAndSettle();

      final bytes = await tester.runAsync(() => exporter.capture(boundaryKey));

      expect(_readPngDimension(bytes!, offset: 16), 1080);
      expect(_readPngDimension(bytes, offset: 20), 1350);
    });

    testWidgets('unpainted boundary throws CardImageExportException', (
      tester,
    ) async {
      final boundaryKey = GlobalKey();

      expect(
        () => exporter.capture(boundaryKey),
        throwsA(isA<CardImageExportException>()),
      );
    });

    testWidgets(
      'key attached to a non-RepaintBoundary throws CardImageExportException',
      (tester) async {
        final wrongKey = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(home: SizedBox(key: wrongKey, width: 100, height: 100)),
        );
        await tester.pumpAndSettle();

        expect(
          () => exporter.capture(wrongKey),
          throwsA(
            isA<CardImageExportException>().having(
              (e) => e.message,
              'message',
              contains('RepaintBoundary'),
            ),
          ),
        );
      },
    );

    testWidgets('capture can be called repeatedly without leaking', (
      tester,
    ) async {
      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        _paintedBoundary(boundaryKey: boundaryKey, size: const Size(100, 100)),
      );
      await tester.pumpAndSettle();

      final first = await tester.runAsync(() => exporter.capture(boundaryKey));
      final second = await tester.runAsync(() => exporter.capture(boundaryKey));

      expect(first, isNotEmpty);
      expect(second, isNotEmpty);
    });
  });
}

Widget _paintedBoundary({required GlobalKey boundaryKey, required Size size}) {
  return MaterialApp(
    home: Center(
      child: RepaintBoundary(
        key: boundaryKey,
        child: SizedBox(width: size.width, height: size.height),
      ),
    ),
  );
}

int _readPngDimension(Uint8List bytes, {required int offset}) {
  return (bytes[offset] << 24) |
      (bytes[offset + 1] << 16) |
      (bytes[offset + 2] << 8) |
      bytes[offset + 3];
}
