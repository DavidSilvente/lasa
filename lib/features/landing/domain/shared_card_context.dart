import 'package:flutter/foundation.dart';

/// Immutable value object representing the shared card context displayed on
/// the landing page.
///
/// Contains only the data needed to render the card preview. The
/// [SharedCardLinkParser] in the application layer produces either a valid
/// instance or a deterministic fallback when the raw parameters are missing or
/// malformed.
///
/// Invariants are enforced with [ArgumentError] and [RangeError], so they hold
/// in release builds as well as debug builds (assertions are removed in
/// release).
@immutable
class SharedCardContext {
  const SharedCardContext._({
    this.title = 'A shared reading card',
    this.progress = 0,
    this.sharer = 'A Lasa reader',
  });

  /// Creates a valid shared card context.
  ///
  /// Throws [ArgumentError] if [title] or [sharer] are empty, and [RangeError]
  /// if [progress] is outside `0..100`.
  factory SharedCardContext({
    required String title,
    required int progress,
    required String sharer,
  }) {
    if (title == '') {
      throw ArgumentError.value(title, 'title', 'must not be empty');
    }
    if (sharer == '') {
      throw ArgumentError.value(sharer, 'sharer', 'must not be empty');
    }
    if (progress < 0 || progress > 100) {
      throw RangeError.range(progress, 0, 100, 'progress');
    }
    return SharedCardContext._(
      title: title,
      progress: progress,
      sharer: sharer,
    );
  }

  /// Deterministic placeholder used when URL params are missing or invalid.
  const factory SharedCardContext.fallback() = SharedCardContext._;

  final String title;
  final int progress;
  final String sharer;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SharedCardContext &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          progress == other.progress &&
          sharer == other.sharer;

  @override
  int get hashCode => Object.hash(title, progress, sharer);

  @override
  String toString() =>
      'SharedCardContext(title: $title, progress: $progress, sharer: $sharer)';
}
