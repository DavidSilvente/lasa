import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/features/landing/infrastructure/url_launcher_store_link_launcher.dart';

void main() {
  group('UrlLauncherStoreLinkLauncher', () {
    const targetUrl = 'https://apps.apple.com/app/lasa';

    test('passes the requested URL to the underlying launcher', () async {
      Uri? launchedUrl;
      final launcher = UrlLauncherStoreLinkLauncher(
        launchUrl: (url) async {
          launchedUrl = url;
          return true;
        },
      );

      await launcher.launch(Uri.parse(targetUrl));

      expect(launchedUrl, equals(Uri.parse(targetUrl)));
    });

    test(
      'throws StoreLaunchFailure when the launcher reports it cannot launch',
      () async {
        final launcher = UrlLauncherStoreLinkLauncher(
          launchUrl: (url) async => false,
        );

        expect(
          () => launcher.launch(Uri.parse(targetUrl)),
          throwsA(
            isA<StoreLaunchFailure>().having(
              (e) => e.url,
              'url',
              Uri.parse(targetUrl),
            ),
          ),
        );
      },
    );

    test('propagates unexpected launcher exceptions', () async {
      final launcher = UrlLauncherStoreLinkLauncher(
        launchUrl: (url) async => throw const FormatException('bad scheme'),
      );

      expect(
        () => launcher.launch(Uri.parse(targetUrl)),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
