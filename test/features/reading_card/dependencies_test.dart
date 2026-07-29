import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  group('MVP dependency surface', () {
    testWidgets('provider package wires dependencies through MultiProvider', (
      tester,
    ) async {
      const value = 'injected';
      await tester.pumpWidget(
        MultiProvider(
          providers: [Provider<String>.value(value: value)],
          child: Builder(
            builder: (context) {
              final resolved = Provider.of<String>(context);
              expect(resolved, value);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(find.byType(MultiProvider), findsOneWidget);
    });

    test('share_plus exposes a callable share entry point', () {
      final share = SharePlus.instance.share;

      expect(share, isA<Function>());
    });
  });
}
