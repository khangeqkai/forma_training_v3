import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/data_rows.dart';
import '../../../../core/widgets/first_sync_notice.dart';
import '../../../../core/widgets/glass_dialog_route.dart';
import '../../../../core/widgets/insight_placeholder.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../controllers/session_rating_chart_controller.dart';
import '../home_strings.dart';
import '../states/session_rating_chart_state.dart';
import 'chart_load_error.dart';
import 'home_card_controls.dart';
import 'session_rating_chart_settings_dialog.dart';

/// Home card: how the user rated their sessions; each bar is that rating's
/// share of all sessions.
class SessionRatingChartWidget extends ConsumerWidget {
  const SessionRatingChartWidget({super.key});

  static const _ratings = [
    'very_easy',
    'easy',
    'moderate',
    'hard',
    'very_hard',
  ];

  Color _colorFor(String rating) {
    switch (rating) {
      case 'very_easy':
        return AppColors.ratingVeryEasy;
      case 'easy':
        return AppColors.ratingEasy;
      case 'moderate':
        return AppColors.ratingModerate;
      case 'hard':
        return AppColors.ratingHard;
      case 'very_hard':
        return AppColors.ratingVeryHard;
      default:
        return AppColors.metricNeutral;
    }
  }

  String _nameFor(String rating) {
    switch (rating) {
      case 'very_easy':
        return HomeStrings.ratingVeryEasy;
      case 'easy':
        return HomeStrings.ratingEasy;
      case 'moderate':
        return HomeStrings.ratingModerate;
      case 'hard':
        return HomeStrings.ratingHard;
      case 'very_hard':
        return HomeStrings.ratingVeryHard;
      default:
        return rating;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sessionRatingChartControllerProvider);

    return InsightCard(
      title: HomeStrings.sessionRatings,
      trailing: HomeSettingsButton(
        onPressed: () => showGlassDialog(
          context: context,
          builder: (context) => const SessionRatingChartSettingsDialog(),
        ),
      ),
      child: ContentSwap(
        child: state.isLoading
            ? const InsightPlaceholder.bars(key: ValueKey('loading'), count: 5)
            : state.hasError
                ? HomeCardPlaceholder(
                    key: const ValueKey('error'),
                    child: _error(ref, state.error!))
                : state.hasData
                    ? KeyedSubtree(
                        key: const ValueKey('content'),
                        child: _chart(context, state))
                    : HomeCardPlaceholder(
                        key: const ValueKey('empty'),
                        child: _noData(context)),
      ),
    );
  }

  Widget _error(WidgetRef ref, String error) {
    return FirstSyncGate(
      compact: true,
      error: error,
      child: ChartLoadError(
        error: error,
        onRetry: () => ref.invalidate(sessionRatingChartControllerProvider),
      ),
    );
  }

  Widget _noData(BuildContext context) {
    return Text(
      HomeStrings.noSessionData,
      style: InsightText.label(context),
    );
  }

  Widget _chart(BuildContext context, SessionRatingChartState state) {
    final chartData = state.chartData!;
    const gap = AppSpacing.sm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(HomeStrings.totalSessions(chartData.totalSessions),
            style: InsightText.quietNumber(context)),
        const SizedBox(height: gap),
        for (final rating in _ratings) ...[
          ShareBar(
            label: _nameFor(rating),
            count: chartData.getCountForRating(rating),
            total: chartData.totalSessions,
            color: _colorFor(rating),
          ),
          if (rating != _ratings.last) const SizedBox(height: gap),
        ],
      ],
    );
  }
}
