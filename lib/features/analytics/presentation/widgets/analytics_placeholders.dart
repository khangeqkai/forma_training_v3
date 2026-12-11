import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/insight_placeholder.dart';

/// What a session's tab (statistics, pull analysis, set breakdown) shows
/// while its data loads: a lead number, a chart and a few rows.
class SessionContentPlaceholder extends StatelessWidget {
  const SessionContentPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          InsightPlaceholder.hero(),
          SizedBox(height: AppSpacing.md),
          InsightPlaceholder.chart(height: AppComponentSizes.chartCompact),
          SizedBox(height: AppSpacing.md),
          InsightPlaceholder.rows(),
        ],
      ),
    );
  }
}

/// What a training session's page shows while the session and its reps
/// load: the title and the cards below it.
class TrainingSessionPagePlaceholder extends StatelessWidget {
  const TrainingSessionPagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InsightPlaceholder(
              child: PlaceholderText(textTheme.headlineMedium!,
                  width: AppComponentSizes.chartCompact),
            ),
            const SizedBox(height: AppSpacing.lg),
            const InsightPlaceholder.chart(height: AppComponentSizes.chartCompact),
            const SizedBox(height: AppSpacing.sm),
            const InsightPlaceholder.chart(height: AppComponentSizes.chartCompact),
            const SizedBox(height: AppSpacing.sm),
            const InsightPlaceholder.chart(height: AppComponentSizes.chartCompact),
          ],
        ),
      ),
    );
  }
}

/// What the session list shows while its first page loads: a few session
/// cards.
class SessionListPlaceholder extends StatelessWidget {
  const SessionListPlaceholder({super.key});

  static const int _cards = 4;

  @override
  Widget build(BuildContext context) {
    return InsightPlaceholder(
      child: Column(
        children: [
          for (var i = 0; i < _cards; i++) ...[
            const PlaceholderBox(height: AppComponentSizes.miniChart),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}
