import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../domain/models/temporal_force_data.dart';
import '../analytics_strings.dart';
import '../providers/temporal_data_providers.dart';
import 'expected_strength_chart_card.dart';
import 'hand_difference_bar_widget.dart';
import 'session_notes_widget.dart';

/// Says the session had a force recording but it can't be read, so its
/// absence is not mistaken for "no curve recorded".
class _DamagedRecordingNotice extends StatelessWidget {
  const _DamagedRecordingNotice();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.error_outline,
            size: AppIconSizes.md, color: colorScheme.error),
        SizedBox(
            width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        Expanded(
          child: Text(
            AnalyticsStrings.forceRecordingDamaged,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: colorScheme.error),
          ),
        ),
      ],
    );
  }
}

class StatisticsContentWidget extends ConsumerWidget {
  final MaxPullSessionEntity session;

  const StatisticsContentWidget({
    super.key,
    required this.session,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Check if session has temporal data
    if (session.temporalDataBlob == null) {
      return _buildBasicStatistics(context, ref);
    }

    final temporalDataAsync = ref.watch(temporalDataProvider(session.id));

    return temporalDataAsync.when(
      data: (data) => _buildStatisticsWithData(context, ref, data),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.xl),
              color: Theme.of(context).colorScheme.error,
            ),
            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            Text(
              AnalyticsStrings.failedToDecodeTemporalData,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicStatistics(BuildContext context, WidgetRef ref) {
    // Use session's max pull values for consistent display
    final maxLeft = session.maxPullLeft;
    final maxRight = session.maxPullRight;

    // Calculate safe area for bottom back button
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final backButtonSpace =
        bottomPadding + 8.0 + (isSmallScreen ? 45.0 : 50.0) + 16.0;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) + backButtonSpace,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (session.temporalDataUnreadable) ...[
            const _DamagedRecordingNotice(),
            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          ],
          // Bar Chart - same design but with basic session data
          ExpectedStrengthChartCard(
            session: session,
            maxLeft: maxLeft,
            maxRight: maxRight,
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),

          // Hand Difference Bar - using max pull values
          HandDifferenceBarWidget(maxLeft: maxLeft, maxRight: maxRight),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),

          // Session Notes
          SessionNotesWidget(session: session),
        ],
      ),
    );
  }


  Widget _buildStatisticsWithData(
    BuildContext context,
    WidgetRef ref,
    List<TemporalForceData> data,
  ) {
    if (data.isEmpty) {
      return const Center(child: Text(AnalyticsStrings.noDataToAnalyze));
    }

    // Calculate force statistics
    final leftData =
        data.where((d) => d.hand == HandSelection.left && d.force > 0).toList();
    final rightData = data
        .where((d) => d.hand == HandSelection.right && d.force > 0)
        .toList();

    final maxLeft = leftData.isEmpty
        ? 0.0
        : leftData.map((d) => d.force).reduce((a, b) => a > b ? a : b);
    final maxRight = rightData.isEmpty
        ? 0.0
        : rightData.map((d) => d.force).reduce((a, b) => a > b ? a : b);

    // Calculate safe area for bottom back button
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final backButtonSpace =
        bottomPadding + 8.0 + (isSmallScreen ? 45.0 : 50.0) + 16.0;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) +
            backButtonSpace,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bar Chart
          ExpectedStrengthChartCard(
            session: session,
            maxLeft: maxLeft,
            maxRight: maxRight,
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),

          // Hand Difference Bar
          HandDifferenceBarWidget(maxLeft: maxLeft, maxRight: maxRight),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),

          // Session Notes
          SessionNotesWidget(session: session),
        ],
      ),
    );
  }
}
