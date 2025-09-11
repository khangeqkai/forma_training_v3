import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../domain/entities/seven_day_effort_stats_entity.dart';
import '../controllers/seven_day_effort_controller.dart';

class SevenDayEffortChartWidget extends ConsumerStatefulWidget {
  final DateTime? selectedDate;

  const SevenDayEffortChartWidget({
    super.key,
    this.selectedDate,
  });

  @override
  ConsumerState<SevenDayEffortChartWidget> createState() => _SevenDayEffortChartWidgetState();
}

class _SevenDayEffortChartWidgetState extends ConsumerState<SevenDayEffortChartWidget> {
  @override
  void initState() {
    super.initState();
    // Load data when widget initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  /// Format effort values for y-axis labels (4 characters max, no units)
  String _formatEffortValue(double value) {
    if (value == 0) return '';
    
    if (value < 1000) {
      // Show full value if under 1000 (e.g., 368)
      return value.toInt().toString();
    } else if (value < 10000) {
      // Show with 1 decimal + k (e.g., 1.9k)
      return '${(value / 1000).toStringAsFixed(1)}k';
    } else {
      // Show as integer + k (e.g., 12k)
      return '${(value / 1000).toInt()}k';
    }
  }

  @override
  void didUpdateWidget(SevenDayEffortChartWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reload data if selected date changes
    if (oldWidget.selectedDate != widget.selectedDate) {
      // Delay the provider modification until after the build cycle
      Future.microtask(() => _loadData());
    }
  }

  void _loadData() {
    ref.read(sevenDayEffortControllerProvider.notifier)
        .loadSevenDayEffort(endDate: widget.selectedDate);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sevenDayEffortControllerProvider);
    final profileState = ref.watch(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;

    return AspectRatio(
      aspectRatio: 1.0, // Square aspect ratio (width = height)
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
          padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Chart title
            Text(
              '7-Day Effort',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
                fontSize: ResponsiveUtils.responsiveFontScale(context) * 16,
              ),
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            
            // Chart content
            Expanded(
              child: state.isLoading
                  ? _buildLoadingState(context)
                  : state.hasError
                      ? _buildErrorState(context, state.errorMessage!)
                      : state.hasData
                          ? _buildChart(context, state.stats!, isMetric)
                          : _buildNoDataState(context),
            ),
          ],
        ),
      ),
    ));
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
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            'Error loading chart',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.error,
              fontSize: ResponsiveUtils.responsiveFontScale(context) * 12,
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
            Icons.show_chart,
            size: ResponsiveUtils.responsiveIconSize(context, 32),
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            'No training data',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              fontSize: ResponsiveUtils.responsiveFontScale(context) * 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(BuildContext context, SevenDayEffortStatsEntity stats, bool isMetric) {
    // Convert data points to chart spots
    final spots = <FlSpot>[];
    for (int i = 0; i < stats.dailyEfforts.length; i++) {
      final effort = stats.dailyEfforts[i];
      final displayValue = isMetric ? effort.totalEffort : UnitConversionService.kgToLbs(effort.totalEffort);
      spots.add(FlSpot(i.toDouble(), displayValue));
    }
    
    // Ensure we have at least one point to avoid fl_chart initialization errors
    if (spots.isEmpty) {
      spots.add(const FlSpot(0, 0));
    }

    // Calculate max Y value with padding
    final maxEffort = isMetric ? stats.maxEffort : UnitConversionService.kgToLbs(stats.maxEffort);
    final maxY = maxEffort > 0 ? (maxEffort * 1.1).clamp(maxEffort + 10, double.infinity) : 100.0;

    return LineChart(
      LineChartData(
        backgroundColor: Colors.transparent,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 4, // 4 horizontal grid lines
          getDrawingHorizontalLine: (value) => FlLine(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 35,
              interval: maxY / 4,
              getTitlesWidget: (value, meta) {
                if (value == 0) return const SizedBox.shrink();
                final formattedValue = _formatEffortValue(value);
                if (formattedValue.isEmpty) return const SizedBox.shrink();
                
                return Text(
                  formattedValue,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                    fontSize: ResponsiveUtils.responsiveFontScale(context) * 10,
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 25,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= stats.dailyEfforts.length) {
                  return const SizedBox.shrink();
                }
                final effort = stats.dailyEfforts[index];
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    effort.dayAbbreviation,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      fontSize: ResponsiveUtils.responsiveFontScale(context) * 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border(
            left: BorderSide(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
              width: 1,
            ),
            bottom: BorderSide(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
              width: 1,
            ),
            top: BorderSide.none,
            right: BorderSide.none,
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: AppColors.chartLeftHand,
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: AppColors.chartLeftHand,
                  strokeWidth: 2,
                  strokeColor: Theme.of(context).colorScheme.surface,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.chartLeftHand.withValues(alpha: 0.3),
                  AppColors.chartLeftHand.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
        minX: 0,
        maxX: 6, // 7 days (0-6)
        minY: 0,
        maxY: maxY,
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final index = spot.x.toInt();
                if (index < 0 || index >= stats.dailyEfforts.length) return null;
                
                final effort = stats.dailyEfforts[index];
                final unit = isMetric ? 'kg⋅s' : 'lbs⋅s';
                
                return LineTooltipItem(
                  '${effort.dayAbbreviation}\n${spot.y.toStringAsFixed(1)} $unit',
                  Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: ResponsiveUtils.responsiveFontScale(context) * 12,
                  ) ?? const TextStyle(),
                );
              }).toList();
            },
            getTooltipColor: (group) => Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
            tooltipBorder: BorderSide(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
            ),
            tooltipRoundedRadius: 8,
          ),
        ),
      ),
    );
  }
}