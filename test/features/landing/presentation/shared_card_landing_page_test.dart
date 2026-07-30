import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/features/landing/application/store_destination_resolver.dart';
import 'package:lasa/features/landing/domain/shared_card_context.dart';
import 'package:lasa/features/landing/infrastructure/url_launcher_store_link_launcher.dart';
import 'package:lasa/features/landing/presentation/shared_card_landing_page.dart';

void main() {
  group('SharedCardLandingPage', () {
    final validContext = SharedCardContext(
      title: 'El Quijote',
      progress: 42,
      sharer: 'Ana',
    );
    const fallbackContext = SharedCardContext.fallback();
    const appStoreUrl = 'https://apps.apple.com/app/lasa';
    const playStoreUrl =
        'https://play.google.com/store/apps/details?id=app.lasa';

    _FakeLauncher createLauncher() => _FakeLauncher();

    testWidgets('renders the shared card with title, progress, and sharer', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SharedCardLandingPage(
            cardContext: validContext,
            storeChoice: const StoreChoice(primaryUrl: appStoreUrl),
            launcher: createLauncher(),
          ),
        ),
      );

      expect(find.text('El Quijote'), findsOneWidget);
      expect(find.text('42%'), findsOneWidget);
      expect(find.text('Shared by Ana'), findsOneWidget);
    });

    testWidgets('renders fallback placeholder when context is fallback', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SharedCardLandingPage(
            cardContext: fallbackContext,
            storeChoice: const StoreChoice(primaryUrl: appStoreUrl),
            launcher: createLauncher(),
          ),
        ),
      );

      expect(find.text(fallbackContext.title), findsOneWidget);
      expect(find.text('Shared by ${fallbackContext.sharer}'), findsOneWidget);
    });

    testWidgets('displays "Get Lasa" as the primary CTA label', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SharedCardLandingPage(
            cardContext: validContext,
            storeChoice: const StoreChoice(primaryUrl: appStoreUrl),
            launcher: createLauncher(),
          ),
        ),
      );

      expect(find.widgetWithText(FilledButton, 'Get Lasa'), findsOneWidget);
    });

    testWidgets(
      'shows an alternate store link when the platform is ambiguous',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: SharedCardLandingPage(
              cardContext: validContext,
              storeChoice: const StoreChoice(
                primaryUrl: appStoreUrl,
                alternateUrl: playStoreUrl,
              ),
              launcher: createLauncher(),
            ),
          ),
        );

        expect(find.text('Get Lasa'), findsOneWidget);
        expect(find.text('Get it on Google Play instead'), findsOneWidget);
      },
    );

    testWidgets(
      'does not show the alternate store link when only a primary store is resolved',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: SharedCardLandingPage(
              cardContext: validContext,
              storeChoice: const StoreChoice(primaryUrl: appStoreUrl),
              launcher: createLauncher(),
            ),
          ),
        );

        expect(find.text('Get it on Google Play instead'), findsNothing);
      },
    );

    testWidgets('launches the primary store URL when the CTA is tapped', (
      tester,
    ) async {
      final launcher = createLauncher();
      await tester.pumpWidget(
        MaterialApp(
          home: SharedCardLandingPage(
            cardContext: validContext,
            storeChoice: const StoreChoice(primaryUrl: appStoreUrl),
            launcher: launcher,
          ),
        ),
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Get Lasa'));
      await tester.pump();

      expect(launcher.launchedUrls, [Uri.parse(appStoreUrl)]);
    });

    testWidgets(
      'launches the alternate store URL when the alternate link is tapped',
      (tester) async {
        final launcher = createLauncher();
        await tester.pumpWidget(
          MaterialApp(
            home: SharedCardLandingPage(
              cardContext: validContext,
              storeChoice: const StoreChoice(
                primaryUrl: appStoreUrl,
                alternateUrl: playStoreUrl,
              ),
              launcher: launcher,
            ),
          ),
        );

        await tester.tap(find.text('Get it on Google Play instead'));
        await tester.pump();

        expect(launcher.launchedUrls, [Uri.parse(playStoreUrl)]);
      },
    );

    testWidgets(
      'shows a SnackBar when the primary launch fails with StoreLaunchFailure',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: SharedCardLandingPage(
              cardContext: validContext,
              storeChoice: const StoreChoice(primaryUrl: appStoreUrl),
              launcher: _FailingLauncher(
                StoreLaunchFailure(Uri.parse(appStoreUrl)),
              ),
            ),
          ),
        );

        await tester.tap(find.widgetWithText(FilledButton, 'Get Lasa'));
        await tester.pumpAndSettle();

        expect(
          find.text('Could not open the store. Please try again.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'shows a SnackBar when the primary launch throws an unexpected exception',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: SharedCardLandingPage(
              cardContext: validContext,
              storeChoice: const StoreChoice(primaryUrl: appStoreUrl),
              launcher: _FailingLauncher(Exception('launch crashed')),
            ),
          ),
        );

        await tester.tap(find.widgetWithText(FilledButton, 'Get Lasa'));
        await tester.pumpAndSettle();

        expect(
          find.text('Could not open the store. Please try again.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('shows a SnackBar when the alternate launch fails', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SharedCardLandingPage(
            cardContext: validContext,
            storeChoice: const StoreChoice(
              primaryUrl: appStoreUrl,
              alternateUrl: playStoreUrl,
            ),
            launcher: _FailingLauncher(
              StoreLaunchFailure(Uri.parse(playStoreUrl)),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Get it on Google Play instead'));
      await tester.pumpAndSettle();

      expect(
        find.text('Could not open the store. Please try again.'),
        findsOneWidget,
      );
    });
  });
}

class _FailingLauncher implements StoreLinkLauncher {
  _FailingLauncher(this.exception);

  final Exception exception;

  @override
  Future<void> launch(Uri url) async => throw exception;
}

class _FakeLauncher implements StoreLinkLauncher {
  final List<Uri> launchedUrls = [];

  @override
  Future<void> launch(Uri url) async {
    launchedUrls.add(url);
  }
}
