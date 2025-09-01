import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../domain/models/temporal_force_data.dart';
import '../providers/temporal_data_providers.dart';
import 'hand_difference_bar_widget.dart';

class StatisticsContentWidget extends ConsumerWidget {
  final MaxPullSessionEntity session;

  const StatisticsContentWidget({
    super.key,
    required this.session,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blobHash = session.temporalDataBlob!.hashCode.toString();
    final temporalDataAsync = ref.watch(temporalDataProvider(blobHash));

    return temporalDataAsync.when(
      data: (data) => _buildStatisticsWithData(context, data),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: ResponsiveUtils.responsiveIconSize(context, 48),
              color: Theme.of(context).colorScheme.error,
            ),
            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            Text(
              'Failed to decode temporal data',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsWithData(
    BuildContext context,
    List<TemporalForceData> data,
  ) {
    if (data.isEmpty) {
      return const Center(child: Text('No data to analyze'));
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
          _buildBarChart(context, maxLeft, maxRight),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),

          // Hand Difference Bar
          HandDifferenceBarWidget(maxLeft: maxLeft, maxRight: maxRight),
        ],
      ),
    );
  }

  Widget _buildBarChart(BuildContext context, double maxLeft, double maxRight) {
    return SizedBox(
      height: 300,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(
                context, AppBorderRadius.card)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(
                      context, AppBorderRadius.card)),
              border: Border.all(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.1),
                width: 0.5,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(
                  context, AppSpacing.md)),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceEvenly,
                  maxY: _calculateMaxY(maxLeft, maxRight),
                  groupsSpace: 100, // Add explicit spacing between groups
                  backgroundColor: Colors.transparent,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(
                    show: true,
                    border: const Border(
                      left: BorderSide.none,
                      bottom: BorderSide(color: Colors.white, width: 1),
                      top: BorderSide.none,
                      right: BorderSide.none,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          String text = '';
                          if (value == 0 && maxLeft > 0) {
                            text = 'Left Hand';
                          }
                          if (value == 1 && maxRight > 0) {
                            text = 'Right Hand';
                          }
                          return Text(
                            text,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Colors.white,
                                ),
                          );
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                  barGroups: _createBarGroups(maxLeft, maxRight),
                  barTouchData: BarTouchData(
                    enabled:
                        false, // Disable touch interaction since tooltips are always visible
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (group) =>
                          Colors.transparent, // Remove background color
                      tooltipBorder: BorderSide.none, // Remove border
                      tooltipRoundedRadius: 0, // Remove rounded corners
                      tooltipPadding: EdgeInsets.zero, // Remove padding
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          '${rod.toY.toStringAsFixed(1)} kg',
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<BarChartGroupData> _createBarGroups(double maxLeft, double maxRight) {
    final groups = <BarChartGroupData>[];

    // Use simple positions and let groupsSpace handle the spacing
    if (maxLeft > 0) {
      groups.add(
        BarChartGroupData(
          x: 0,
          barRods: [
            BarChartRodData(
              toY: maxLeft,
              color: AppColors.chartLeftHand,
              width: 50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(6),
              ),
              rodStackItems: [],
              backDrawRodData: BackgroundBarChartRodData(show: false),
            ),
          ],
          showingTooltipIndicators: [0], // Always show tooltip for this bar
        ),
      );
    }

    if (maxRight > 0) {
      groups.add(
        BarChartGroupData(
          x: 1, // Simple sequential positioning
          barRods: [
            BarChartRodData(
              toY: maxRight,
              color: AppColors.chartRightHand,
              width: 50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(6),
              ),
              rodStackItems: [],
              backDrawRodData: BackgroundBarChartRodData(show: false),
            ),
          ],
          showingTooltipIndicators: [0], // Always show tooltip for this bar
        ),
      );
    }

    return groups;
  }

  double _calculateMaxY(double maxLeft, double maxRight) {
    final overallMax = [maxLeft, maxRight].reduce((a, b) => a > b ? a : b);
    if (overallMax == 0) return 100.0;

    // Add 20% padding above the max value, minimum 10kg more
    return (overallMax * 1.2).clamp(overallMax + 10, double.infinity);
  }
}