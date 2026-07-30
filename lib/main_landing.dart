import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/theme/lasa_theme.dart';
import 'features/landing/application/shared_card_link_parser.dart';
import 'features/landing/application/store_destination_resolver.dart';
import 'features/landing/infrastructure/url_launcher_store_link_launcher.dart';
import 'features/landing/presentation/shared_card_landing_page.dart';

/// Placeholder store listing URLs for the landing page CTA.
///
/// These must be replaced with the final App Store and Google Play listing
/// URLs before deployment. They are isolated here so the web entry point
/// compiles and runs without real store accounts.
const String _kPlaceholderAppStoreUrl = 'https://apps.apple.com/app/lasa';
const String _kPlaceholderPlayStoreUrl =
    'https://play.google.com/store/apps/details?id=app.lasa';

/// Composition root for the shared-card landing page on Flutter Web.
///
/// Parses [Uri.base] (or an injected URI for tests), resolves the platform
/// store destination, and renders [SharedCardLandingPage]. The existing native
/// [LasaApp] is not used here so the landing page remains a static, stateless
/// web target.
void main() {
  runApp(const LandingAppRoot());
}

/// Web landing composition root.
///
/// [uri] defaults to [Uri.base] when null. [platform] defaults to
/// [defaultTargetPlatform] when null. Both are nullable so tests can inject
/// deterministic values while production uses `const LandingAppRoot()`.
class LandingAppRoot extends StatelessWidget {
  const LandingAppRoot({
    super.key,
    this.uri,
    this.platform,
    this.launcher = const UrlLauncherStoreLinkLauncher(),
  });

  final Uri? uri;
  final TargetPlatform? platform;
  final StoreLinkLauncher launcher;

  @override
  Widget build(BuildContext context) {
    final effectiveUri = uri ?? Uri.base;
    final effectivePlatform = platform ?? defaultTargetPlatform;

    final cardContext = const SharedCardLinkParser().parse(effectiveUri);
    final storeChoice = StoreDestinationResolver(
      appStoreUrl: _kPlaceholderAppStoreUrl,
      playStoreUrl: _kPlaceholderPlayStoreUrl,
    ).resolve(effectivePlatform);

    return MaterialApp(
      title: 'Lasa',
      debugShowCheckedModeBanner: false,
      theme: LasaTheme.light(),
      home: SharedCardLandingPage(
        cardContext: cardContext,
        storeChoice: storeChoice,
        launcher: launcher,
      ),
    );
  }
}
