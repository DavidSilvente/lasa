import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/lasa_app.dart';
import 'core/error/error_reporter.dart';
import 'features/reading_card/application/card_share_coordinator.dart';
import 'features/reading_card/data/demo_session_catalog.dart';
import 'features/reading_card/infrastructure/repaint_boundary_image_exporter.dart';
import 'features/reading_card/infrastructure/share_plus_card_share_gateway.dart';

void main() {
  runApp(const LasaAppRoot());
}

/// Composition root for the Lasa MVP.
///
/// Injects the immutable demo session catalog and the share coordinator
/// through [MultiProvider] so the UI layer consumes only those dependencies.
/// The coordinator receives a vendor-free [ErrorReporter] seam that routes
/// failures through Flutter's own error channel in every build mode; no Sentry,
/// Firebase, or other telemetry vendor is added for the MVP.
class LasaAppRoot extends StatelessWidget {
  const LasaAppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<DemoSessionCatalog>.value(value: const DemoSessionCatalog()),
        Provider<CardShareCoordinator>.value(
          value: CardShareCoordinator(
            exporter: const RepaintBoundaryImageExporter(),
            gateway: SharePlusCardShareGateway(),
            errorReporter: const DebugErrorReporter(),
          ),
        ),
      ],
      child: const LasaApp(),
    );
  }
}
