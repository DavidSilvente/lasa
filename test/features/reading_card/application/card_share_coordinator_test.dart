import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/core/error/error_reporter.dart';
import 'package:lasa/features/reading_card/application/card_share_coordinator.dart';
import 'package:lasa/features/reading_card/infrastructure/repaint_boundary_image_exporter.dart';
import 'package:lasa/features/reading_card/infrastructure/share_plus_card_share_gateway.dart';

void main() {
  group('CardShareCoordinator', () {
    late FakeCardImageExporter exporter;
    late FakeCardShareGateway gateway;
    late FakeErrorReporter errorReporter;
    late CardShareCoordinator coordinator;

    setUp(() {
      exporter = FakeCardImageExporter();
      gateway = FakeCardShareGateway();
      errorReporter = FakeErrorReporter();
      coordinator = CardShareCoordinator(
        exporter: exporter,
        gateway: gateway,
        errorReporter: errorReporter,
      );
    });

    test('sequences capture then share', () async {
      final boundaryKey = GlobalKey();
      final origin = Rect.fromLTWH(10, 20, 30, 40);
      exporter.bytesToReturn = Uint8List.fromList([1, 2, 3]);

      await coordinator.share(boundaryKey, origin);

      expect(exporter.capturedKey, same(boundaryKey));
      expect(gateway.sharedBytes, exporter.bytesToReturn);
      expect(gateway.sharedOrigin, origin);
      expect(gateway.shareCallCount, 1);
      expect(errorReporter.reports, isEmpty);
    });

    test('propagates capture failure and reports it', () async {
      final boundaryKey = GlobalKey();
      final origin = Rect.fromLTWH(10, 20, 30, 40);
      exporter.exceptionToThrow = const CardImageExportException(
        'capture failed',
      );

      await expectLater(
        () => coordinator.share(boundaryKey, origin),
        throwsA(isA<CardImageExportException>()),
      );
      expect(gateway.shareCallCount, 0);
      expect(errorReporter.reports, hasLength(1));
      expect(
        errorReporter.reports.first.error,
        isA<CardImageExportException>(),
      );
      expect(errorReporter.reports.first.context?['operation'], 'share');
    });

    test('propagates share failure and reports it', () async {
      final boundaryKey = GlobalKey();
      final origin = Rect.fromLTWH(10, 20, 30, 40);
      exporter.bytesToReturn = Uint8List.fromList([1, 2, 3]);
      gateway.exceptionToThrow = const CardShareException('share unavailable');

      await expectLater(
        () => coordinator.share(boundaryKey, origin),
        throwsA(isA<CardShareException>()),
      );
      expect(gateway.shareCallCount, 1);
      expect(errorReporter.reports, hasLength(1));
      expect(errorReporter.reports.first.error, isA<CardShareException>());
      expect(errorReporter.reports.first.context?['origin'], origin.toString());
    });

    test('uses DebugErrorReporter by default', () {
      final defaultCoordinator = CardShareCoordinator(
        exporter: exporter,
        gateway: gateway,
      );

      expect(defaultCoordinator.errorReporter, isA<DebugErrorReporter>());
    });
  });
}

class FakeCardImageExporter implements CardImageExporter {
  Uint8List? bytesToReturn;
  Object? exceptionToThrow;
  GlobalKey? capturedKey;

  @override
  Future<Uint8List> capture(GlobalKey key) async {
    capturedKey = key;
    if (exceptionToThrow != null) throw exceptionToThrow!;
    return bytesToReturn!;
  }
}

class FakeCardShareGateway implements CardShareGateway {
  Uint8List? sharedBytes;
  Rect? sharedOrigin;
  Object? exceptionToThrow;
  int shareCallCount = 0;

  @override
  Future<void> sharePng(Uint8List bytes, Rect origin) async {
    sharedBytes = bytes;
    sharedOrigin = origin;
    shareCallCount++;
    if (exceptionToThrow != null) throw exceptionToThrow!;
  }
}

class Report {
  Report({required this.error, required this.stackTrace, this.context});

  final Object error;
  final StackTrace? stackTrace;
  final Map<String, dynamic>? context;
}

class FakeErrorReporter implements ErrorReporter {
  final List<Report> reports = [];

  @override
  void report(
    Object error,
    StackTrace? stackTrace, {
    Map<String, dynamic>? context,
  }) {
    reports.add(Report(error: error, stackTrace: stackTrace, context: context));
  }
}
