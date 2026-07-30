import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/features/landing/infrastructure/url_launcher_store_link_launcher.dart';
import 'package:lasa/main_landing.dart';

void main() {
  group('LandingAppRoot', () {
    testWidgets('renders shared card from injected URI params', (tester) async {
      await tester.pumpWidget(
        LandingAppRoot(
          uri: Uri.parse(
            'https://lasa.app/?title=El%20Quijote&progress=42&sharer=Ana',
          ),
          platform: TargetPlatform.iOS,
          launcher: _FakeLauncher(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('El Quijote'), findsOneWidget);
      expect(find.text('42%'), findsOneWidget);
      expect(find.text('Shared by Ana'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Get Lasa'), findsOneWidget);
    });

    testWidgets('renders fallback card when URI params are missing', (
      tester,
    ) async {
      await tester.pumpWidget(
        LandingAppRoot(
          uri: Uri.parse('https://lasa.app/'),
          platform: TargetPlatform.iOS,
          launcher: _FakeLauncher(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('A shared reading card'), findsOneWidget);
      expect(find.text('Shared by A Lasa reader'), findsOneWidget);
    });

    testWidgets('shows alternate store link on ambiguous platform', (
      tester,
    ) async {
      await tester.pumpWidget(
        LandingAppRoot(
          uri: Uri.parse(
            'https://lasa.app/?title=Book&progress=10&sharer=Alex',
          ),
          platform: TargetPlatform.linux,
          launcher: _FakeLauncher(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Get it on Google Play instead'), findsOneWidget);
    });

    testWidgets('hides alternate store link on iOS', (tester) async {
      await tester.pumpWidget(
        LandingAppRoot(
          uri: Uri.parse(
            'https://lasa.app/?title=Book&progress=10&sharer=Alex',
          ),
          platform: TargetPlatform.iOS,
          launcher: _FakeLauncher(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Get it on Google Play instead'), findsNothing);
    });

    testWidgets('launches primary store URL when CTA is tapped', (
      tester,
    ) async {
      final launcher = _FakeLauncher();
      const appStoreUrl = 'https://apps.apple.com/app/lasa';

      await tester.pumpWidget(
        LandingAppRoot(
          uri: Uri.parse(
            'https://lasa.app/?title=Book&progress=10&sharer=Alex',
          ),
          platform: TargetPlatform.iOS,
          launcher: launcher,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Get Lasa'));
      await tester.pump();

      expect(launcher.launchedUrls, [Uri.parse(appStoreUrl)]);
    });

    testWidgets('launches Play Store URL on Android when CTA is tapped', (
      tester,
    ) async {
      final launcher = _FakeLauncher();
      const playStoreUrl =
          'https://play.google.com/store/apps/details?id=app.lasa';

      await tester.pumpWidget(
        LandingAppRoot(
          uri: Uri.parse(
            'https://lasa.app/?title=Book&progress=10&sharer=Alex',
          ),
          platform: TargetPlatform.android,
          launcher: launcher,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Get it on Google Play instead'), findsNothing);

      await tester.tap(find.widgetWithText(FilledButton, 'Get Lasa'));
      await tester.pump();

      expect(launcher.launchedUrls, [Uri.parse(playStoreUrl)]);
    });
  });
}

class _FakeLauncher implements StoreLinkLauncher {
  final List<Uri> launchedUrls = [];

  @override
  Future<void> launch(Uri url) async {
    launchedUrls.add(url);
  }
}
