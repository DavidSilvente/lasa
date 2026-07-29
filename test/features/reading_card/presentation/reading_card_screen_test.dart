import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lasa/features/reading_card/application/card_share_coordinator.dart';
import 'package:lasa/features/reading_card/data/demo_session_catalog.dart';
import 'package:lasa/features/reading_card/infrastructure/repaint_boundary_image_exporter.dart';
import 'package:lasa/features/reading_card/infrastructure/share_plus_card_share_gateway.dart';
import 'package:lasa/features/reading_card/presentation/reading_achievement_card.dart';
import 'package:lasa/features/reading_card/presentation/reading_card_screen.dart';
import 'package:provider/provider.dart';

void main() {
  group('ReadingCardScreen', () {
    testWidgets('displays the first demo session card', (tester) async {
      await tester.pumpWidget(_pumpScreen(catalog: const DemoSessionCatalog()));
      await tester.pumpAndSettle();

      expect(find.byType(ReadingAchievementCard), findsOneWidget);
      expect(
        find.text(const DemoSessionCatalog().first.bookTitle),
        findsOneWidget,
      );
      expect(_findShareButton(), findsOneWidget);
    });

    testWidgets('scales the preview to fit a narrow screen', (tester) async {
      tester.view.physicalSize = const Size(300, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_pumpScreen(catalog: const DemoSessionCatalog()));
      await tester.pumpAndSettle();

      final fittedBoxSize = tester.getSize(find.byType(FittedBox));
      final cardSize = tester.getSize(find.byType(ReadingAchievementCard));

      expect(fittedBoxSize.width, 300);
      expect(cardSize.width, 360);
      expect(
        find.text(const DemoSessionCatalog().first.bookTitle),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps the card at natural size on a wide screen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_pumpScreen(catalog: const DemoSessionCatalog()));
      await tester.pumpAndSettle();

      expect(find.byType(ReadingAchievementCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'tapping share invokes coordinator with boundary key and origin',
      (tester) async {
        final coordinator = FakeCardShareCoordinator();
        await tester.pumpWidget(
          _pumpScreen(
            catalog: const DemoSessionCatalog(),
            coordinator: coordinator,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(_findShareButton());
        await tester.pump();

        expect(coordinator.shareCallCount, 1);
        expect(coordinator.lastBoundaryKey, isNotNull);
        expect(coordinator.lastOrigin, isNotNull);
      },
    );

    testWidgets('disables share button while sharing and ignores repeat taps', (
      tester,
    ) async {
      final coordinator = FakeCardShareCoordinator();
      await tester.pumpWidget(
        _pumpScreen(
          catalog: const DemoSessionCatalog(),
          coordinator: coordinator,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(_findShareButton());
      await tester.pump();

      final button = tester.widget<ButtonStyleButton>(_findButton());
      expect(button.onPressed, isNull);
      expect(coordinator.shareCallCount, 1);

      await tester.tap(_findShareButton());
      await tester.pump();
      expect(coordinator.shareCallCount, 1);

      coordinator.complete();
      await tester.pumpAndSettle();

      final buttonAfter = tester.widget<ButtonStyleButton>(_findButton());
      expect(buttonAfter.onPressed, isNotNull);
    });

    testWidgets('shows SnackBar when capture fails and keeps card', (
      tester,
    ) async {
      final coordinator = FakeCardShareCoordinator(
        exceptionToThrow: const CardImageExportException('capture failed'),
      );
      await tester.pumpWidget(
        _pumpScreen(
          catalog: const DemoSessionCatalog(),
          coordinator: coordinator,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(_findShareButton());
      await tester.pump();

      coordinator.complete();
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('capture failed'), findsOneWidget);
      expect(find.byType(ReadingAchievementCard), findsOneWidget);
      expect(
        find.text(const DemoSessionCatalog().first.bookTitle),
        findsOneWidget,
      );
    });

    testWidgets(
      'shows SnackBar when native share is unavailable and keeps card',
      (tester) async {
        final coordinator = FakeCardShareCoordinator(
          exceptionToThrow: const CardShareException('unavailable'),
        );
        await tester.pumpWidget(
          _pumpScreen(
            catalog: const DemoSessionCatalog(),
            coordinator: coordinator,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(_findShareButton());
        await tester.pump();

        coordinator.complete();
        await tester.pumpAndSettle();

        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.textContaining('unavailable'), findsOneWidget);
        expect(find.byType(ReadingAchievementCard), findsOneWidget);
        expect(
          find.text(const DemoSessionCatalog().first.bookTitle),
          findsOneWidget,
        );
      },
    );
  });
}

Widget _pumpScreen({
  required DemoSessionCatalog catalog,
  CardShareCoordinator? coordinator,
}) {
  return MultiProvider(
    providers: [
      Provider<DemoSessionCatalog>.value(value: catalog),
      if (coordinator != null)
        Provider<CardShareCoordinator>.value(value: coordinator),
    ],
    child: const MaterialApp(home: ReadingCardScreen()),
  );
}

Finder _findShareButton() => find.byTooltip('Compartir');

Finder _findButton() => find.descendant(
  of: _findShareButton(),
  matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
);

class FakeCardImageExporter implements CardImageExporter {
  @override
  Future<Uint8List> capture(GlobalKey key) async => Uint8List(0);
}

class FakeCardShareGateway implements CardShareGateway {
  @override
  Future<void> sharePng(Uint8List bytes, Rect origin) async {}
}

class FakeCardShareCoordinator extends CardShareCoordinator {
  FakeCardShareCoordinator({this.exceptionToThrow})
    : super(exporter: FakeCardImageExporter(), gateway: FakeCardShareGateway());

  final Object? exceptionToThrow;
  final Completer<void> _completer = Completer<void>();
  int shareCallCount = 0;
  GlobalKey? lastBoundaryKey;
  Rect? lastOrigin;

  @override
  Future<void> share(GlobalKey boundaryKey, Rect origin) async {
    shareCallCount++;
    lastBoundaryKey = boundaryKey;
    lastOrigin = origin;
    await _completer.future;
    if (exceptionToThrow != null) throw exceptionToThrow!;
  }

  void complete() {
    if (!_completer.isCompleted) _completer.complete();
  }
}
