import 'dart:math' as math;

import '../analytics_strings.dart';
import 'insight_force_format.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../domain/entities/training_breakdown_analytics_entity.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../domain/services/temporal_data_decoder.dart';
import '../../../../core/services/zstd_compression_service.dart';
import '../providers/session_target_providers.dart';

/// Chart showing force-over-time for a single rep
class RepForceOverTimeChartWidget extends ConsumerStatefulWidget {
  final TrainingBreakdownAnalyticsEntity breakdown;
  final TrainingSessionAnalyticsEntity session;

  const RepForceOverTimeChartWidget({
    super.key,
    required this.breakdown,
    required this.session,
  });

  @override
  ConsumerState<RepForceOverTimeChartWidget> createState() =>
      _RepForceOverTimeChartWidgetState();
}

class _RepForceOverTimeChartWidgetState
    extends ConsumerState<RepForceOverTimeChartWidget> {
  /// Smallest height of the force axis, in kg.
  static const double _minAxisKg = 8;

  List<TemporalForceData>? _forceData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTemporalData();
  }

  Future<void> _loadTemporalData() async {
    if (widget.breakdown.temporalBlobUnreadable) {
      setState(() {
        _error = 'This rep\'s force recording is damaged';
        _isLoading = false;
      });
      return;
    }
    if (widget.breakdown.temporalBlobData == null) {
      setState(() {
        _error = 'No temporal data available';
        _isLoading = false;
      });
      return;
    }

    try {
      // temporal_blob_data is already base64-decoded in the provider
      final zstdDecompressed = await ZstdCompressionService.decodeStoredBlob(
          widget.breakdown.temporalBlobData!);

      // RLE-Delta decode
      if (!mounted) return;
      final temporalData = await TemporalDataDecoder.decode(zstdDecompressed);
      if (!mounted) return;

      setState(() {
        _forceData = temporalData;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Error loading chart: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
        ),
      );
    }

    if (_error != null || _forceData == null || _forceData!.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.show_chart,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.xl),
                color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: AppOpacity.x30),
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              Text(
                _error ?? 'No force data available',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: AppOpacity.x50),
                    ),
              ),
            ],
          ),
        ),
      );
    }

    return _buildChart(context);
  }

  Widget _buildChart(BuildContext context) {
    final force = InsightForceFormat.watch(ref);
    // Get target force for this rep
    final target = watchRepTarget(ref, widget.session, _findRepInProfile());
    final targetForce = target is RepTargetKg ? target.kg : null;
    final lowerBound = targetForce != null ? targetForce * 0.9 : null;
    final upperBound = targetForce != null ? targetForce * 1.1 : null;

    // Convert temporal data to chart spots
    final spots = <FlSpot>[];
    for (int i = 0; i < _forceData!.length; i++) {
      final data = _forceData![i];
      spots.add(FlSpot(data.timestampMs / 1000.toDouble(), data.force));
    }

    // Find max force for Y-axis scaling
    final maxForce = _forceData!
        .map((d) => d.force)
        .reduce((a, b) => a > b ? a : b);

    // Include target zone upper bound in Y-axis calculation
    final maxValue = upperBound != null
        ? [maxForce, upperBound].reduce((a, b) => a > b ? a : b)
        : maxForce;
    // A rep of all-zero samples with no target still gets a visible axis
    final yMax = math.max((maxValue * 1.2).ceilToDouble(), _minAxisKg);

    final chart = Padding(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: AppOpacity.x10),
                strokeWidth: 1,
              );
            },
            getDrawingVerticalLine: (value) {
              return FlLine(
                color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: AppOpacity.x10),
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    force.axisLabel(value),
                    style: Theme.of(context).textTheme.labelMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: AppOpacity.x70),
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${value.toInt()}s',
                    style: Theme.of(context).textTheme.labelMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: AppOpacity.x70),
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
            border: Border.all(
              color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: AppOpacity.x20),
            ),
          ),
          minX: 0,
          maxX: widget.breakdown.actualDurationSeconds,
          minY: 0,
          maxY: yMax,
          lineBarsData: [
            // Target line (dashed)
            if (targetForce != null)
              LineChartBarData(
                spots: [
                  FlSpot(0, targetForce),
                  FlSpot(widget.breakdown.actualDurationSeconds, targetForce),
                ],
                isCurved: false,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x50),
                barWidth: 2,
                isStrokeCapRound: false,
                dotData: const FlDotData(show: false),
                dashArray: const [5, 5],
              ),
            // Lower bound line (dashed) - 90% of target
            if (lowerBound != null)
              LineChartBarData(
                spots: [
                  FlSpot(0, lowerBound),
                  FlSpot(widget.breakdown.actualDurationSeconds, lowerBound),
                ],
                isCurved: false,
                color: AppColors.metricRising.withValues(alpha: AppOpacity.x50),
                barWidth: 1,
                isStrokeCapRound: false,
                dotData: const FlDotData(show: false),
                dashArray: const [3, 3],
              ),
            // Upper bound line (dashed) - 110% of target
            if (upperBound != null)
              LineChartBarData(
                spots: [
                  FlSpot(0, upperBound),
                  FlSpot(widget.breakdown.actualDurationSeconds, upperBound),
                ],
                isCurved: false,
                color: AppColors.metricRising.withValues(alpha: AppOpacity.x50),
                barWidth: 1,
                isStrokeCapRound: false,
                dotData: const FlDotData(show: false),
                dashArray: const [3, 3],
              ),
            // Actual force line
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Theme.of(context).colorScheme.primary,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x10),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            enabled: true,
            touchTooltipData: LineTouchTooltipData(
              tooltipRoundedRadius: 8,
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  return LineTooltipItem(
                    '${force.withUnit(spot.y, gap: '')}\n${spot.x.toStringAsFixed(1)}s',
                    Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
    // No band drawn: say why rather than leave it out silently
    if (target is! RepTargetUnavailable) return chart;
    return Column(
      children: [
        Expanded(child: chart),
        Text(
          AnalyticsStrings.targetUnavailable(target.reason),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
              ),
        ),
      ],
    );
  }

  RepSnapshot? _findRepInProfile() {
    // Find matching rep in profile snapshot
    if (widget.breakdown.setIndex > widget.session.trainingProfileSnapshot.sets.length) {
      return null;
    }

    final setSnapshot =
        widget.session.trainingProfileSnapshot.sets[widget.breakdown.setIndex - 1];

    // repIndex now counts ALL reps (including rest) - directly use as array index
    final repIndexInSet = widget.breakdown.repIndex - 1; // Convert from 1-based to 0-based

    if (repIndexInSet >= setSnapshot.repetitions.length || repIndexInSet < 0) {
      return null;
    }

    return setSnapshot.repetitions[repIndexInSet];
  }
}
