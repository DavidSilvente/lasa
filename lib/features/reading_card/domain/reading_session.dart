import 'package:flutter/foundation.dart';

/// Immutable value object representing a completed reading session.
///
/// Contains the data needed to render a shareable achievement card.
@immutable
class ReadingSession {
  const ReadingSession({
    required this.bookTitle,
    required this.duration,
    required this.pagesRead,
    required this.completedAt,
    required this.streakDays,
  });

  final String bookTitle;
  final int duration;
  final int pagesRead;
  final DateTime completedAt;
  final int streakDays;

  ReadingSession copyWith({
    String? bookTitle,
    int? duration,
    int? pagesRead,
    DateTime? completedAt,
    int? streakDays,
  }) {
    return ReadingSession(
      bookTitle: bookTitle ?? this.bookTitle,
      duration: duration ?? this.duration,
      pagesRead: pagesRead ?? this.pagesRead,
      completedAt: completedAt ?? this.completedAt,
      streakDays: streakDays ?? this.streakDays,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReadingSession &&
          runtimeType == other.runtimeType &&
          bookTitle == other.bookTitle &&
          duration == other.duration &&
          pagesRead == other.pagesRead &&
          completedAt == other.completedAt &&
          streakDays == other.streakDays;

  @override
  int get hashCode =>
      Object.hash(bookTitle, duration, pagesRead, completedAt, streakDays);

  @override
  String toString() =>
      'ReadingSession(bookTitle: $bookTitle, duration: $duration, '
      'pagesRead: $pagesRead, completedAt: $completedAt, streakDays: $streakDays)';
}
