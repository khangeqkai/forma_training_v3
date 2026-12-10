import 'package:flutter/material.dart';
import '../../../../core/widgets/first_sync_notice.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/session_rating_chart_controller.dart';
import 'session_rating_chart_settings_dialog.dart';
import '../../../../core/theme/app_theme.dart';
import '../home_strings.dart';
import '../../../../core/widgets/glass_card.dart';

class SessionRatingChartWidget extends ConsumerWidget {
  const SessionRatingChartWidget({super.key});

  Color _getColorForRating(String rating) {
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

  String _getDisplayNameForRating(String rating) {
    switch (rating) {
      case 'very_easy':
        return 'Very Easy';
      case 'easy':
        return 'Easy';
      case 'moderate':
        return 'Moderate';
      case 'hard':
        return 'Hard';
      case 'very_hard':
        return 'Very Hard';
      default:
        return rating;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sessionRatingChartControllerProvider);

    return AspectRatio(
      aspectRatio: 1.0,
      child: GlassCard(
        child: Padding(
          padding: EdgeInsets.all(
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Chart header with settings icon
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    HomeStrings.sessionRatings,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.settings,
                      color: Theme.of(context).colorScheme.primary,
                      size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                    ),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) =>
                            const SessionRatingChartSettingsDialog(),
                      );
                    },
                  ),
                ],
              ),

              // Chart content
              Expanded(
                child: state.isLoading
                    ? _buildLoadingState(context)
                    : state.hasError
                        ? _buildErrorState(context, state.error!)
                        : state.hasData
                            ? _buildChart(context, state)
                            : _buildNoDataState(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: SizedBox(
        width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
        height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return FirstSyncGate(
      compact: true,
      error: error,
      child: _buildLoadErrorState(context, error),
    );
  }

  Widget _buildLoadErrorState(BuildContext context, String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
            color: Theme.of(context).colorScheme.error,
          ),
          SizedBox(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            HomeStrings.errorLoadingChart,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoDataState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x40),
          ),
          SizedBox(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            HomeStrings.noSessionData,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: AppOpacity.x60),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(BuildContext context, state) {
    final chartData = state.chartData!;
    final ratings = ['very_easy', 'easy', 'moderate', 'hard', 'very_hard'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Total sessions display
        Padding(
          padding: EdgeInsets.only(
            bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
          ),
          child: Text(
            '${chartData.totalSessions} total sessions',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: AppOpacity.x70),
                ),
          ),
        ),

        // Horizontal bar chart
        Expanded(
          child: ListView.builder(
            itemCount: ratings.length,
            itemBuilder: (context, index) {
              final rating = ratings[index];
              final count = chartData.getCountForRating(rating);
              final maxCount = chartData.totalSessions > 0
                  ? chartData.totalSessions.toDouble()
                  : 1.0;
              final percentage = chartData.totalSessions > 0
                  ? (count / chartData.totalSessions) * 100
                  : 0.0;

              return Padding(
                padding: EdgeInsets.only(
                  bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Rating label
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _getDisplayNameForRating(rating),
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: AppOpacity.x80),
                                  ),
                        ),
                        Text(
                          '$count (${percentage.toStringAsFixed(0)}%)',
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: AppOpacity.x60),
                                  ),
                        ),
                      ],
                    ),
                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.xs / 2)),
                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                      child: SizedBox(
                        height: AppSpacing.md,
                        child: Stack(
                          children: [
                            // Background
                            Container(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surface
                                  .withValues(alpha: AppOpacity.x20),
                            ),
                            // Filled portion
                            FractionallySizedBox(
                              widthFactor: count / maxCount,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: _getColorForRating(rating),
                                  borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
