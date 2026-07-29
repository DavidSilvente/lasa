import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Exception thrown when a card image cannot be exported from a
/// [RepaintBoundary].
class CardImageExportException implements Exception {
  const CardImageExportException(this.message);

  final String message;

  @override
  String toString() => 'CardImageExportException: $message';
}

/// Abstract seam for capturing a widget tree as PNG bytes.
///
/// Keeps native rendering details out of the application layer.
abstract class CardImageExporter {
  /// Captures the widget bound to [key] as PNG bytes.
  ///
  /// Throws [CardImageExportException] if the boundary is not painted.
  Future<Uint8List> capture(GlobalKey key);
}

/// Captures a [RepaintBoundary] as a PNG image at 3x pixel ratio.
///
/// The fixed 360×450 logical card becomes a 1080×1350 PNG suitable for
/// sharing. The underlying [ui.Image] is disposed after encoding.
class RepaintBoundaryImageExporter implements CardImageExporter {
  const RepaintBoundaryImageExporter();

  static const double _pixelRatio = 3.0;

  @override
  Future<Uint8List> capture(GlobalKey key) async {
    final renderObject = key.currentContext?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) {
      throw const CardImageExportException(
        'RepaintBoundary is not painted or the key is invalid',
      );
    }
    final boundary = renderObject;

    final image = await boundary.toImage(pixelRatio: _pixelRatio);
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw const CardImageExportException(
          'Failed to encode the boundary as PNG',
        );
      }
      return byteData.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }
}
