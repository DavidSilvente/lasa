import 'dart:typed_data';
import 'dart:ui';

import 'package:share_plus/share_plus.dart';

/// Exception thrown when the native share action cannot be completed.
class CardShareException implements Exception {
  const CardShareException(this.message);

  final String message;

  @override
  String toString() => 'CardShareException: $message';
}

/// Abstract seam for presenting a PNG image through the native share sheet.
///
/// Keeps plugin-specific parameters out of the application layer.
abstract class CardShareGateway {
  /// Shares [bytes] as a PNG image anchored to [origin].
  ///
  /// Throws [CardShareException] when the native share sheet is unavailable
  /// or the underlying platform call fails.
  Future<void> sharePng(Uint8List bytes, Rect origin);
}

/// Adapts [CardShareGateway] to `share_plus` using in-memory PNG bytes.
///
/// Uses [XFile.fromData] with MIME `image/png` and a `fileNameOverrides` so
/// the shared file is named consistently across platforms. A
/// [ShareResultStatus.unavailable] result is converted to a deterministic
/// [CardShareException] so the failure reaches the UI.
class SharePlusCardShareGateway implements CardShareGateway {
  SharePlusCardShareGateway({SharePlus? sharePlus})
    : _sharePlus = sharePlus ?? SharePlus.instance;

  final SharePlus _sharePlus;

  static const String _fileName = 'lasa_card.png';

  @override
  Future<void> sharePng(Uint8List bytes, Rect origin) async {
    try {
      final result = await _sharePlus.share(
        ShareParams(
          files: [
            XFile.fromData(bytes, mimeType: 'image/png', path: _fileName),
          ],
          fileNameOverrides: const [_fileName],
          sharePositionOrigin: origin,
        ),
      );
      if (result.status == ShareResultStatus.unavailable) {
        throw const CardShareException(
          'Native share sheet is unavailable on this platform',
        );
      }
    } on CardShareException {
      rethrow;
    } catch (e) {
      throw CardShareException('Share failed: $e');
    }
  }
}
