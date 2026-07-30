import 'package:flutter/foundation.dart';

/// Result of resolving a store destination for the current platform.
///
/// [primaryUrl] is always set. [alternateUrl] is non-null only when platform
/// detection is ambiguous, giving the visitor a visible fallback choice.
@immutable
class StoreChoice {
  const StoreChoice({required this.primaryUrl, this.alternateUrl});

  final String primaryUrl;
  final String? alternateUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StoreChoice &&
          runtimeType == other.runtimeType &&
          primaryUrl == other.primaryUrl &&
          alternateUrl == other.alternateUrl;

  @override
  int get hashCode => Object.hash(primaryUrl, alternateUrl);

  @override
  String toString() =>
      'StoreChoice(primaryUrl: $primaryUrl, alternateUrl: $alternateUrl)';
}

/// Resolves the platform-appropriate store destination.
///
/// iOS targets the App Store, Android targets the Play Store, and every other
/// platform falls back to the App Store as primary with the Play Store shown as
/// an alternate.
@immutable
class StoreDestinationResolver {
  const StoreDestinationResolver({
    required this.appStoreUrl,
    required this.playStoreUrl,
  });

  final String appStoreUrl;
  final String playStoreUrl;

  /// Resolves [platform] to a [StoreChoice].
  StoreChoice resolve(TargetPlatform platform) {
    switch (platform) {
      case TargetPlatform.iOS:
        return StoreChoice(primaryUrl: appStoreUrl);
      case TargetPlatform.android:
        return StoreChoice(primaryUrl: playStoreUrl);
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return StoreChoice(primaryUrl: appStoreUrl, alternateUrl: playStoreUrl);
    }
  }
}
