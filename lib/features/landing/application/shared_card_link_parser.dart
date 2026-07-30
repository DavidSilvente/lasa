import 'package:flutter/foundation.dart';

import '../domain/shared_card_context.dart';

/// Parses an allowlisted set of query parameters from a landing [Uri] into a
/// [SharedCardContext].
///
/// Only `title`, `progress`, and `sharer` are read. Values are trimmed and
/// percent-decoded. If any required value is missing, empty after trimming, or
/// malformed, a deterministic fallback context is returned so the page always
/// renders safely.
@immutable
class SharedCardLinkParser {
  const SharedCardLinkParser();

  static const _titleKey = 'title';
  static const _progressKey = 'progress';
  static const _sharerKey = 'sharer';

  /// Parses [uri] and returns a [SharedCardContext].
  ///
  /// [Uri.queryParameters] already percent-decodes the query string, so this
  /// parser only trims whitespace and validates the allowlisted values. Any
  /// malformed encoding or invalid value returns the deterministic fallback.
  SharedCardContext parse(Uri uri) {
    final Map<String, String> params;
    try {
      params = uri.queryParameters;
    } on FormatException {
      return SharedCardContext.fallback();
    }

    final title = _decode(params[_titleKey]);
    final sharer = _decode(params[_sharerKey]);
    final progress = _parseProgress(params[_progressKey]);

    if (title == null || sharer == null || progress == null) {
      return SharedCardContext.fallback();
    }

    return SharedCardContext(title: title, progress: progress, sharer: sharer);
  }

  String? _decode(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  int? _parseProgress(String? raw) {
    if (raw == null) return null;
    final value = int.tryParse(raw.trim());
    if (value == null || value < 0 || value > 100) return null;
    return value;
  }
}
