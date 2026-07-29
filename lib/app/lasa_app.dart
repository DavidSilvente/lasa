import 'package:flutter/material.dart';

import '../core/theme/lasa_theme.dart';
import '../features/reading_card/presentation/reading_card_screen.dart';

/// Application shell for the Lasa MVP.
///
/// Wires a light Material theme and a single home route that hosts the
/// reading card screen. Dependencies are provided via Provider at the root.
class LasaApp extends StatelessWidget {
  const LasaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lasa',
      debugShowCheckedModeBanner: false,
      theme: LasaTheme.light(),
      home: const ReadingCardScreen(),
    );
  }
}
