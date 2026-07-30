import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart' as url_launcher;

/// Failure surfaced when a store link cannot be launched.
///
/// Callers can display this to the visitor as an inline error or snackbar.
@immutable
class StoreLaunchFailure implements Exception {
  const StoreLaunchFailure(this.url);

  final Uri url;

  @override
  String toString() => 'StoreLaunchFailure: unable to launch $url';
}

/// Gateway for launching store URLs from user interaction.
///
/// The default implementation delegates to `package:url_launcher`. A
/// [launchUrl] callback can be injected for tests or for platforms where the
/// default launcher needs custom behavior.
abstract class StoreLinkLauncher {
  const StoreLinkLauncher();

  /// Launches [url] and surfaces any failure through [StoreLaunchFailure].
  Future<void> launch(Uri url);
}

/// [StoreLinkLauncher] adapter backed by `package:url_launcher`.
@immutable
class UrlLauncherStoreLinkLauncher implements StoreLinkLauncher {
  const UrlLauncherStoreLinkLauncher({
    Future<bool> Function(Uri url) launchUrl = url_launcher.launchUrl,
  }) : _launchUrl = launchUrl;

  final Future<bool> Function(Uri url) _launchUrl;

  @override
  Future<void> launch(Uri url) async {
    final ok = await _launchUrl(url);
    if (!ok) throw StoreLaunchFailure(url);
  }
}
