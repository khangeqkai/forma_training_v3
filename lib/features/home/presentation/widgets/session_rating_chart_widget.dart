import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../controllers/session_rating_chart_controller.dart';
import 'session_rating_chart_settings_dialog.dart';

class SessionRatingChartWidget extends ConsumerWidget {
  const SessionRatingChartWidget({super.key});

  Color _getColorForRating(String rating) {
    switch (rating) {
      case 'very_easy':
        return Colors.green[600]!;
      case 'easy':
        return Colors.lightGreen[500]!;
      case 'moderate':
        return Colors.yellow[700]!;
      case 'hard':
        return Colors.orange[600]!;
      case 'very_hard':
        return Colors.red[600]!;
      default:
        return Colors.grey;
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
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF3B3E46),
          borderRadius: BorderRadius.circular(AppBorderRadius.large),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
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
                    'Session Ratings',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w700,
                          fontSize:
                              ResponsiveUtils.responsiveFontScale(context) * 16,
                        ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.settings,
                      color: Theme.of(context).colorScheme.primary,
                      size: ResponsiveUtils.responsiveIconSize(context, 20),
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
        width: ResponsiveUtils.responsiveIconSize(context, 24),
        height: ResponsiveUtils.responsiveIconSize(context, 24),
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: ResponsiveUtils.responsiveIconSize(context, 32),
            color: Theme.of(context).colorScheme.error,
          ),
          SizedBox(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            'Error loading chart',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                  fontSize:
                      ResponsiveUtils.responsiveFontScale(context) * 12,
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
            size: ResponsiveUtils.responsiveIconSize(context, 32),
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
          ),
          SizedBox(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            'No session data',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                  fontSize:
                      ResponsiveUtils.responsiveFontScale(context) * 12,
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
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                  fontSize:
                      ResponsiveUtils.responsiveFontScale(context) * 12,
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
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.8),
                                    fontSize: ResponsiveUtils
                                            .responsiveFontScale(context) *
                                        11,
                                  ),
                        ),
                        Text(
                          '$count (${percentage.toStringAsFixed(0)}%)',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.6),
                                    fontSize: ResponsiveUtils
                                            .responsiveFontScale(context) *
                                        10,
                                  ),
                        ),
                      ],
                    ),
                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.xs / 2)),
                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: SizedBox(
                        height: 16,
                        child: Stack(
                          children: [
                            // Background
                            Container(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surface
                                  .withValues(alpha: 0.2),
                            ),
                            // Filled portion
                            FractionallySizedBox(
                              widthFactor: count / maxCount,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: _getColorForRating(rating),
                                  borderRadius: BorderRadius.circular(4),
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
