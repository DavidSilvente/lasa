import 'package:flutter/material.dart';

import '../application/store_destination_resolver.dart';
import '../domain/shared_card_context.dart';
import '../infrastructure/url_launcher_store_link_launcher.dart';

const double _maxCardWidth = 420;
const double _cardPadding = 32;

/// Visible error shown when a store link cannot be launched.
const String kStoreLaunchErrorMessage =
    'Could not open the store. Please try again.';

/// Static landing page for a shared reading card.
///
/// Displays the card context (title, progress, sharer) and a platform-aware
/// "Get Lasa" CTA that launches the resolved store URL. When platform detection
/// is ambiguous, an alternate store link is shown below the primary CTA.
class SharedCardLandingPage extends StatelessWidget {
  const SharedCardLandingPage({
    super.key,
    required this.cardContext,
    required this.storeChoice,
    required this.launcher,
  });

  final SharedCardContext cardContext;
  final StoreChoice storeChoice;
  final StoreLinkLauncher launcher;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxCardWidth),
          child: Padding(
            padding: const EdgeInsets.all(_cardPadding),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(_cardPadding),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildCardHeader(textTheme),
                    const SizedBox(height: 24),
                    _buildTitle(textTheme),
                    const SizedBox(height: 16),
                    _buildProgress(textTheme),
                    const SizedBox(height: 32),
                    _buildPrimaryCta(context),
                    if (storeChoice.alternateUrl != null)
                      _buildAlternateLink(context, textTheme),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardHeader(TextTheme textTheme) {
    return Text(
      'Shared by ${cardContext.sharer}',
      style: textTheme.labelLarge?.copyWith(color: Colors.black54),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildTitle(TextTheme textTheme) {
    return Text(
      cardContext.title,
      style: textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        height: 1.15,
      ),
      textAlign: TextAlign.center,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildProgress(TextTheme textTheme) {
    return Text(
      '${cardContext.progress}%',
      style: textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w900),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildPrimaryCta(BuildContext context) {
    return FilledButton(
      onPressed: () => _launchUrl(context, storeChoice.primaryUrl),
      child: const Text('Get Lasa'),
    );
  }

  Widget _buildAlternateLink(BuildContext context, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: TextButton(
        onPressed: () => _launchUrl(context, storeChoice.alternateUrl!),
        child: Text(
          'Get it on Google Play instead',
          style: textTheme.labelLarge,
        ),
      ),
    );
  }

  Future<void> _launchUrl(BuildContext context, String url) async {
    try {
      await launcher.launch(Uri.parse(url));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(kStoreLaunchErrorMessage)));
    }
  }
}
