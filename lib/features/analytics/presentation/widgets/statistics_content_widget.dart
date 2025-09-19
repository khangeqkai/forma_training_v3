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
import '../../../profile/domain/entities/user_profile_entity.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../domain/entities/expected_strength_result_entity.dart';
import '../providers/temporal_data_providers.dart';
import 'hand_difference_bar_widget.dart';
import 'session_notes_widget.dart';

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

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),

          // Session Notes
          SessionNotesWidget(session: session),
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
              child: FutureBuilder<ExpectedStrengthResultEntity?>(
                future: _calculateExpectedStrength(ref, climbingMetrics),
                builder: (context, expectedStrengthSnapshot) {
                  final expectedStrengthResult = expectedStrengthSnapshot.data;
                  final maxY = _calculateMaxYWithDualGrades(maxLeft, maxRight, expectedStrengthResult);
                  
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
                            // Add horizontal reference line(s) if expected strength available
                            extraLinesData: expectedStrengthResult != null ? ExtraLinesData(
                              horizontalLines: _buildExpectedStrengthLines(expectedStrengthResult),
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
                                  return _buildTooltipWithComparison(rod.toY, expectedStrengthResult?.strengthKg);
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                      
                      // Legend at bottom of container
                      if (expectedStrengthResult != null) 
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
                                  'Power for your climbing grades based on your bodyweight',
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

  Future<ExpectedStrengthResultEntity?> _calculateExpectedStrength(
    WidgetRef ref,
    ClimbingMetricsEntity? climbingMetrics,
  ) async {
    // Use session's grade snapshot instead of live climbing metrics
    if (!session.hasClimbingGradeData) {
      return null;
    }

    // Use session's recorded body weight if available, otherwise null
    final bodyWeightKg = session.currentWeight;
    if (bodyWeightKg == null) {
      return null;
    }

    // Create a temporary climbing metrics entity from session snapshot
    final sessionGradeSnapshot = ClimbingMetricsEntity(
      id: 'session_snapshot', // temporary ID
      userId: session.userId,
      gender: climbingMetrics?.gender ?? const Gender.other(), // fallback to current user's gender
      weightKg: bodyWeightKg,
      heightCm: climbingMetrics?.heightCm ?? 170.0, // fallback height (not used in strength calc)
      boulderingScale: session.boulderingScale,
      boulderingGrade: session.boulderingGrade,
      sportClimbingScale: session.sportClimbingScale,
      sportClimbingGrade: session.sportClimbingGrade,
      createdAt: session.createdAt,
      updatedAt: session.updatedAt,
    );

    try {
      final calculatorService = ref.read(climbingGradeStrengthCalculatorServiceProvider);
      final result = await calculatorService.calculateExpectedStrengthWithGrade(
        climbingMetrics: sessionGradeSnapshot,
        bodyWeightKg: bodyWeightKg,
      );

      return result; // Service now returns ExpectedStrengthResultEntity? directly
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

  List<HorizontalLine> _buildExpectedStrengthLines(ExpectedStrengthResultEntity result) {
    final lines = <HorizontalLine>[];
    
    
    if (result.shouldDisplayAsSingleLine) {
      // Single line with combined grade display
      lines.addAll([
        // Main dashed line
        HorizontalLine(
          y: result.strengthKg,
          color: Colors.white.withValues(alpha: 0.8),
          strokeWidth: 2,
          dashArray: [5, 5],
          label: HorizontalLineLabel(
            show: true,
            alignment: Alignment.topRight,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            labelResolver: (line) => '${result.strengthKg.toStringAsFixed(1)}kg',
          ),
        ),
        // Grade label on left
        HorizontalLine(
          y: result.strengthKg,
          color: Colors.transparent,
          strokeWidth: 0,
          label: HorizontalLineLabel(
            show: true,
            alignment: Alignment.topLeft,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            labelResolver: (line) => result.combinedGradeDisplay,
          ),
        ),
      ]);
    } else {
      // Two separate lines for dual grades (>5kg apart)
      lines.addAll([
        // Primary (higher) strength line
        HorizontalLine(
          y: result.strengthKg,
          color: Colors.white.withValues(alpha: 0.8),
          strokeWidth: 2,
          dashArray: [5, 5],
          label: HorizontalLineLabel(
            show: true,
            alignment: Alignment.topRight,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            labelResolver: (line) => '${result.strengthKg.toStringAsFixed(1)}kg',
          ),
        ),
        // Primary grade label
        HorizontalLine(
          y: result.strengthKg,
          color: Colors.transparent,
          strokeWidth: 0,
          label: HorizontalLineLabel(
            show: true,
            alignment: Alignment.topLeft,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            labelResolver: (line) => result.grade,
          ),
        ),
        // Secondary (lower) strength line
        HorizontalLine(
          y: result.secondaryStrengthKg!,
          color: Colors.white.withValues(alpha: 0.6), // Slightly more transparent
          strokeWidth: 1.5,
          dashArray: [3, 3], // Shorter dashes
          label: HorizontalLineLabel(
            show: true,
            alignment: Alignment.topRight,
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w500,
              fontSize: 11,
            ),
            labelResolver: (line) => '${result.secondaryStrengthKg!.toStringAsFixed(1)}kg',
          ),
        ),
        // Secondary grade label
        HorizontalLine(
          y: result.secondaryStrengthKg!,
          color: Colors.transparent,
          strokeWidth: 0,
          label: HorizontalLineLabel(
            show: true,
            alignment: Alignment.topLeft,
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w500,
              fontSize: 11,
            ),
            labelResolver: (line) => result.secondaryGrade!,
          ),
        ),
      ]);
    }
    
    return lines;
  }

  double _calculateMaxYWithDualGrades(double maxLeft, double maxRight, ExpectedStrengthResultEntity? result) {
    final values = [maxLeft, maxRight];
    
    // Include both expected strength values if available
    if (result != null) {
      values.add(result.strengthKg);
      if (result.secondaryStrengthKg != null) {
        values.add(result.secondaryStrengthKg!);
      }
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