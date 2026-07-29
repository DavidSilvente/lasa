import 'package:flutter/foundation.dart';

import '../domain/reading_session.dart';

/// Static, in-memory catalog of demo reading sessions.
///
/// No persistence or network access is performed.
@immutable
class DemoSessionCatalog {
  const DemoSessionCatalog();

  static final List<ReadingSession> _sessions = [
    ReadingSession(
      bookTitle: 'Cien años de soledad',
      duration: 45,
      pagesRead: 23,
      completedAt: DateTime(2024, 6, 15, 18, 30),
      streakDays: 5,
    ),
    ReadingSession(
      bookTitle: 'Crónica de una muerte anunciada',
      duration: 30,
      pagesRead: 14,
      completedAt: DateTime(2024, 6, 14, 9, 15),
      streakDays: 4,
    ),
    ReadingSession(
      bookTitle: 'La sombra del viento',
      duration: 60,
      pagesRead: 38,
      completedAt: DateTime(2024, 6, 13, 22, 0),
      streakDays: 3,
    ),
  ];

  List<ReadingSession> get allSessions => List.unmodifiable(_sessions);

  ReadingSession get first => _sessions.first;
}
