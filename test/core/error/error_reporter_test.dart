import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/core/error/error_reporter.dart';

void main() {
  group('DebugErrorReporter', () {
    final capturedDetails = <FlutterErrorDetails>[];
    FlutterExceptionHandler? previousOnError;

    setUp(() {
      previousOnError = FlutterError.onError;
      FlutterError.onError = capturedDetails.add;
    });

    tearDown(() {
      FlutterError.onError = previousOnError;
      capturedDetails.clear();
    });

    test('reports errors through FlutterError in all build modes', () {
      const reporter = DebugErrorReporter();
      final stack = StackTrace.current;
      const context = {'operation': 'share', 'origin': 'Rect.zero'};

      reporter.report('boom', stack, context: context);

      expect(capturedDetails, hasLength(1));
      expect(capturedDetails.single.exception, 'boom');
      expect(capturedDetails.single.stack, stack);
      final info = capturedDetails.single.informationCollector!().toList();
      expect(info, isNotEmpty);
      expect(info.first.toString(), contains('Context:'));
      expect(info.first.toString(), contains('operation'));
    });

    test('reports errors without a stack trace or context', () {
      const reporter = DebugErrorReporter();

      reporter.report('something went wrong', null);

      expect(capturedDetails, hasLength(1));
      expect(capturedDetails.single.exception, 'something went wrong');
      expect(capturedDetails.single.stack, isNull);
      expect(capturedDetails.single.informationCollector, isNull);
    });

    test('logs error, stack trace and context in debug mode', () {
      const reporter = DebugErrorReporter();
      final logs = <String>[];
      debugPrint = (String? message, {int? wrapWidth}) =>
          logs.add(message ?? '');
      addTearDown(() => debugPrint = debugPrintSynchronously);

      const context = {'operation': 'share', 'origin': 'Rect.zero'};
      reporter.report('boom', StackTrace.current, context: context);

      expect(logs, contains(contains('Error reported: boom')));
      expect(logs, contains(contains('Context:')));
      expect(logs, contains(contains('operation')));
    });
  });
}
