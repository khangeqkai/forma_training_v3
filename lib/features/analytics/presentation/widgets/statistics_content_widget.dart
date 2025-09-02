import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';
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
    // Check if session has temporal data
    if (session.temporalDataBlob == null) {
      return _buildBasicStatistics(context, ref);
    }

    final blobHash = session.temporalDataBlob!.hashCode.toString();
    final temporalDataAsync = ref.watch(temporalDataProvider(blobHash));

    return temporalDataAsync.when(
      data: (data) => _buildStatisticsWithData(context, ref, data),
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
          // Bar Chart - same design but with basic session data
          _buildBarChart(context, ref, maxLeft, maxRight),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),

          // Hand Difference Bar - using max pull values
          HandDifferenceBarWidget(maxLeft: maxLeft, maxRight: maxRight),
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
          _buildBarChart(context, ref, maxLeft, maxRight),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),

          // Hand Difference Bar
          HandDifferenceBarWidget(maxLeft: maxLeft, maxRight: maxRight),
        ],
      ),
    );
  }

  Widget _buildBarChart(BuildContext context, WidgetRef ref, double maxLeft, double maxRight) {
    final climbingMetricsAsync = ref.watch(currentUserClimbingMetricsProvider);
    
    return climbingMetricsAsync.when(
      data: (climbingMetrics) => _buildBarChartWithData(
        context, 
        ref,
        maxLeft, 
        maxRight, 
        climbingMetrics,
      ),
      loading: () => _buildBarChartWithData(context, ref, maxLeft, maxRight, null),
      error: (error, stack) => _buildBarChartWithData(context, ref, maxLeft, maxRight, null),
    );
  }

  Widget _buildBarChartWithData(
    BuildContext context, 
    WidgetRef ref,
    double maxLeft, 
    double maxRight, 
    ClimbingMetricsEntity? climbingMetrics,
  ) {
    return SizedBox(
      height: 340, // Increased height to accommodate legend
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
              child: FutureBuilder<double?>(
                future: _calculateExpectedStrength(ref, climbingMetrics),
                builder: (context, expectedStrengthSnapshot) {
                  final expectedStrength = expectedStrengthSnapshot.data;
                  final maxY = _calculateMaxY(maxLeft, maxRight, expectedStrength);
                  
                  return Column(
                    children: [
                      // Bar Chart
                      Expanded(
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceEvenly,
                            maxY: maxY,
                            groupsSpace: 100,
                            backgroundColor: Colors.transparent,
                            gridData: const FlGridData(show: false),
                            // Add horizontal reference line if expected strength available
                            extraLinesData: expectedStrength != null ? ExtraLinesData(
                              horizontalLines: [
                                HorizontalLine(
                                  y: expectedStrength,
                                  color: Colors.white.withValues(alpha: 0.8),
                                  strokeWidth: 2,
                                  dashArray: [5, 5], // Dashed line
                                  label: HorizontalLineLabel(
                                    show: true,
                                    alignment: Alignment.topRight,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                    labelResolver: (line) => '${expectedStrength.toStringAsFixed(1)}kg',
                                  ),
                                ),
                              ],
                            ) : null,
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
                              enabled: false,
                              touchTooltipData: BarTouchTooltipData(
                                getTooltipColor: (group) => Colors.transparent,
                                tooltipBorder: BorderSide.none,
                                tooltipRoundedRadius: 0,
                                tooltipPadding: EdgeInsets.zero,
                                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                  return _buildTooltipWithComparison(rod.toY, expectedStrength);
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                      
                      // Legend at bottom of container
                      if (expectedStrength != null) 
                        Padding(
                          padding: EdgeInsets.only(
                            top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                          ),
                          child: Row(
                            children: [
                              // Dotted line indicator
                              Container(
                                width: 20,
                                height: 2,
                                decoration: const BoxDecoration(
                                  color: Colors.white70,
                                ),
                                child: CustomPaint(
                                  painter: DottedLinePainter(),
                                ),
                              ),
                              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                              
                              // Legend text
                              Expanded(
                                child: Text(
                                  'Expected power for your highest climbing grade',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.white70,
                                    fontSize: ResponsiveUtils.responsiveFontScale(context) * 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<double?> _calculateExpectedStrength(
    WidgetRef ref,
    ClimbingMetricsEntity? climbingMetrics,
  ) async {
    if (climbingMetrics == null || !climbingMetrics.hasAnyClimbingGrade) {
      return null;
    }

    // Use session's recorded body weight if available, otherwise null
    final bodyWeightKg = session.currentWeight;
    if (bodyWeightKg == null) {
      return null;
    }

    try {
      final calculatorService = ref.read(climbingGradeStrengthCalculatorServiceProvider);
      final result = await calculatorService.calculateExpectedStrengthKg(
        climbingMetrics: climbingMetrics,
        bodyWeightKg: bodyWeightKg,
      );

      return result; // Service now returns double? directly
    } catch (e) {
      return null; // Return null if any error occurs
    }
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

  BarTooltipItem? _buildTooltipWithComparison(double actualValue, double? expectedStrength) {
    // Hide values less than 5kg
    if (actualValue < 5.0) {
      return null;
    }
    
    // If no expected strength, show just the kg value
    if (expectedStrength == null) {
      return BarTooltipItem(
        '${actualValue.toStringAsFixed(1)}kg',
        const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      );
    }
    
    // Calculate percentage over/under expected: ((actual - expected) / expected) * 100
    final percentageDifference = (((actualValue - expectedStrength) / expectedStrength) * 100).round();
    final isAboveExpected = actualValue > expectedStrength;
    
    // Choose icon text and color based on performance
    final iconText = isAboveExpected ? '↗' : '↘';  // Unicode arrows as simple trending indicators
    final color = isAboveExpected ? Colors.green : Colors.red;
    
    return BarTooltipItem(
      '${actualValue.toStringAsFixed(1)} ${percentageDifference.abs()}% $iconText',
      TextStyle(
        color: color,
        fontWeight: FontWeight.bold,
        fontSize: 14,
      ),
    );
  }

  double _calculateMaxY(double maxLeft, double maxRight, double? expectedStrength) {
    final values = [maxLeft, maxRight];
    
    // Include expected strength in max calculation if available
    if (expectedStrength != null) {
      values.add(expectedStrength);
    }
    
    final actualMax = values.reduce((a, b) => a > b ? a : b);
    
    if (actualMax == 0) return 100.0;

    // Add 20% padding above the max value, minimum 10kg more
    return (actualMax * 1.2).clamp(actualMax + 10, double.infinity);
  }
}

class DottedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 2;

    const dashWidth = 3.0;
    const dashSpace = 2.0;
    double startX = 0;

    while (startX < size.width) {
      final endX = (startX + dashWidth).clamp(0.0, size.width);
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(endX, size.height / 2),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}