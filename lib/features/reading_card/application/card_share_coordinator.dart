import 'package:flutter/material.dart';

import '../../../core/error/error_reporter.dart';
import '../infrastructure/repaint_boundary_image_exporter.dart';
import '../infrastructure/share_plus_card_share_gateway.dart';

/// Orchestrates capturing the reading card as a PNG and sharing it.
///
/// Sequences the [CardImageExporter] and [CardShareGateway] seams, reports
/// failures through [ErrorReporter], and lets any failure propagate to the
/// caller so the UI can show a SnackBar.
class CardShareCoordinator {
  const CardShareCoordinator({
    required CardImageExporter exporter,
    required CardShareGateway gateway,
    ErrorReporter? errorReporter,
  }) : _exporter = exporter,
       _gateway = gateway,
       _errorReporter = errorReporter ?? const DebugErrorReporter();

  final CardImageExporter _exporter;
  final CardShareGateway _gateway;
  final ErrorReporter _errorReporter;

  /// The [ErrorReporter] used to report capture or share failures.
  ErrorReporter get errorReporter => _errorReporter;

  /// Captures the widget bound to [boundaryKey] and opens the share sheet
  /// anchored to [origin].
  Future<void> share(GlobalKey boundaryKey, Rect origin) async {
    try {
      final bytes = await _exporter.capture(boundaryKey);
      await _gateway.sharePng(bytes, origin);
    } catch (e, st) {
      _errorReporter.report(
        e,
        st,
        context: {'operation': 'share', 'origin': origin.toString()},
      );
      rethrow;
    }
  }
}
