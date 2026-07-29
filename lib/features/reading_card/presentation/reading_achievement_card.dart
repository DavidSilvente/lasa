import 'package:flutter/material.dart';

import '../domain/reading_session.dart';

const double _cardWidth = 360;
const double _cardHeight = 450;

/// Achievement-style reading summary card.
///
/// Renders on a fixed 360×450 logical canvas wrapped in a [RepaintBoundary]
/// so it can be captured as a 1080×1350 PNG at 3× pixel ratio.
class ReadingAchievementCard extends StatelessWidget {
  const ReadingAchievementCard({
    super.key,
    this.boundaryKey,
    required this.session,
  });

  final GlobalKey? boundaryKey;
  final ReadingSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return RepaintBoundary(
      key: boundaryKey,
      child: SizedBox(
        width: _cardWidth,
        height: _cardHeight,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(textTheme),
                const SizedBox(height: 24),
                _buildTitle(textTheme),
                const SizedBox(height: 32),
                _buildMetrics(textTheme),
                const Spacer(),
                _buildFooter(textTheme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(TextTheme textTheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Lectura completada',
            style: textTheme.labelLarge?.copyWith(
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        _buildStreakChip(textTheme),
      ],
    );
  }

  Widget _buildStreakChip(TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE6A75E).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_fire_department,
            size: 16,
            color: Color(0xFFE6A75E),
          ),
          const SizedBox(width: 4),
          Text(
            '${session.streakDays}',
            style: textTheme.labelLarge?.copyWith(
              color: const Color(0xFFE6A75E),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle(TextTheme textTheme) {
    return Text(
      session.bookTitle,
      style: textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        height: 1.15,
      ),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildMetrics(TextTheme textTheme) {
    return Row(
      children: [
        Expanded(
          child: _Metric(
            value: '${session.duration}',
            label: 'min',
            textTheme: textTheme,
          ),
        ),
        Container(width: 1, height: 56, color: Colors.black12),
        Expanded(
          child: _Metric(
            value: '${session.pagesRead}',
            label: 'páginas',
            textTheme: textTheme,
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(TextTheme textTheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Completado el', style: textTheme.labelMedium),
            const SizedBox(height: 2),
            Text(
              _formatDate(session.completedAt),
              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        Text(
          'Lasa',
          style: textTheme.labelLarge?.copyWith(
            color: Colors.black26,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  static String _formatDate(DateTime date) {
    const months = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.value,
    required this.label,
    required this.textTheme,
  });

  final String value;
  final String label;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: textTheme.labelLarge),
      ],
    );
  }
}
