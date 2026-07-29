import 'package:flutter/foundation.dart';

/// Internal observability seam for reporting errors without depending on
/// Sentry, Crashlytics, Firebase, or other telemetry vendors.
///
/// Implementations decide how (or whether) to record the supplied error,
/// stack trace and optional context.
abstract class ErrorReporter {
  /// Reports [error] together with [stackTrace] and optional [context].
  void report(
    Object error,
    StackTrace? stackTrace, {
    Map<String, dynamic>? context,
  });
}

/// Vendor-free implementation of [ErrorReporter] that routes errors through
/// Flutter's own reporting channel.
///
/// In all build modes it reports via [FlutterError.reportError] so failures are
/// not silently swallowed in release/profile. In debug mode it also prints the
/// error, stack trace and optional context to the console for local debugging.
/// No Sentry, Crashlytics, Firebase, or other telemetry vendor is used.
class DebugErrorReporter implements ErrorReporter {
  const DebugErrorReporter();

  @override
  void report(
    Object error,
    StackTrace? stackTrace, {
    Map<String, dynamic>? context,
  }) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        informationCollector: context != null
            ? () => [DiagnosticsNode.message('Context: $context')]
            : null,
      ),
    );

    if (kDebugMode) {
      debugPrint('Error reported: $error');
      if (stackTrace != null) debugPrint('$stackTrace');
      if (context != null) debugPrint('Context: $context');
    }
  }
}
