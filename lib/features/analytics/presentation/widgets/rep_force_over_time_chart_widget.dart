import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../domain/entities/training_breakdown_analytics_entity.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../domain/services/temporal_data_decoder.dart';
import '../../../../core/services/zstd_compression_service.dart';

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
  List<TemporalForceData>? _forceData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTemporalData();
  }

  Future<void> _loadTemporalData() async {
    if (widget.breakdown.temporalBlobData == null) {
      setState(() {
        _error = 'No temporal data available';
        _isLoading = false;
      });
      return;
    }

    try {
      // temporal_blob_data is already base64-decoded in the provider
      // It's now zstd-compressed binary data that we need to decompress
      final zstdCompressedData = widget.breakdown.temporalBlobData!;

      print('🔍 [RepChart] Temporal data length: ${zstdCompressedData.length}');
      print('🔍 [RepChart] First 4 bytes: ${zstdCompressedData.length >= 4 ? [zstdCompressedData[0], zstdCompressedData[1], zstdCompressedData[2], zstdCompressedData[3]] : "too short"}');

      // Verify this is Zstd data (magic bytes 0x28B52FFD)
      if (zstdCompressedData.length < 4 ||
          zstdCompressedData[0] != 0x28 ||
          zstdCompressedData[1] != 0xB5 ||
          zstdCompressedData[2] != 0x2F ||
          zstdCompressedData[3] != 0xFD) {
        print('❌ [RepChart] Invalid Zstd header. Expected: [40, 181, 47, 253]');
        setState(() {
          _error = 'Invalid temporal data format (missing Zstd header)';
          _isLoading = false;
        });
        return;
      }

      print('✅ [RepChart] Zstd header valid, decompressing...');

      // Zstd decompress
      final zstdDecompressed =
          await ZstdCompressionService.decompressTemporalBlob(zstdCompressedData);

      if (zstdDecompressed == null) {
        print('❌ [RepChart] Decompression failed');
        setState(() {
          _error = 'Failed to decompress data';
          _isLoading = false;
        });
        return;
      }

      print('✅ [RepChart] Decompressed ${zstdDecompressed.length} bytes');

      // RLE-Delta decode
      final temporalData = await TemporalDataDecoder.decode(zstdDecompressed);

      print('✅ [RepChart] Decoded ${temporalData.length} data points');

      setState(() {
        _forceData = temporalData;
        _isLoading = false;
      });
    } catch (e, stack) {
      print('❌ [RepChart] Error: $e');
      print('❌ [RepChart] Stack: $stack');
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
                size: ResponsiveUtils.responsiveIconSize(context, 48),
                color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.3),
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              Text(
                _error ?? 'No force data available',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.5),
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
    // Get target force for this rep
    final targetForce = _getTargetForceForRep();
    final lowerBound = targetForce != null ? targetForce * 0.9 : null;
    final upperBound = targetForce != null ? targetForce * 1.1 : null;

    print('📊 [RepChart] Target force: $targetForce, Lower: $lowerBound, Upper: $upperBound');
    print('📊 [RepChart] Set: ${widget.breakdown.setIndex}, Rep: ${widget.breakdown.repIndex}');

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
    final yMax = (maxValue * 1.2).ceilToDouble();

    return Padding(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.1),
                strokeWidth: 1,
              );
            },
            getDrawingVerticalLine: (value) {
              return FlLine(
                color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.1),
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
                    '${value.toInt()}kg',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                      fontSize: 10 * ResponsiveUtils.responsiveFontScale(context),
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
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                      fontSize: 10 * ResponsiveUtils.responsiveFontScale(context),
                    ),
                  );
                },
              ),
            ),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(
              color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.2),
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
                color: Colors.white.withValues(alpha: 0.5),
                barWidth: 2,
                isStrokeCapRound: false,
                dotData: FlDotData(show: false),
                dashArray: [5, 5],
              ),
            // Lower bound line (dashed) - 90% of target
            if (lowerBound != null)
              LineChartBarData(
                spots: [
                  FlSpot(0, lowerBound),
                  FlSpot(widget.breakdown.actualDurationSeconds, lowerBound),
                ],
                isCurved: false,
                color: Colors.orange.withValues(alpha: 0.5),
                barWidth: 1,
                isStrokeCapRound: false,
                dotData: FlDotData(show: false),
                dashArray: [3, 3],
              ),
            // Upper bound line (dashed) - 110% of target
            if (upperBound != null)
              LineChartBarData(
                spots: [
                  FlSpot(0, upperBound),
                  FlSpot(widget.breakdown.actualDurationSeconds, upperBound),
                ],
                isCurved: false,
                color: Colors.orange.withValues(alpha: 0.5),
                barWidth: 1,
                isStrokeCapRound: false,
                dotData: FlDotData(show: false),
                dashArray: [3, 3],
              ),
            // Actual force line
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Theme.of(context).colorScheme.primary,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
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
                    '${spot.y.toStringAsFixed(1)}kg\n${spot.x.toStringAsFixed(1)}s',
                    TextStyle(
                      color: Colors.white,
                      fontSize: 12 * ResponsiveUtils.responsiveFontScale(context),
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
  }

  double? _getTargetForceForRep() {
    final repSnapshot = _findRepInProfile();
    if (repSnapshot == null) return null;

    final targetLoad = repSnapshot.targetLoad;
    if (targetLoad == null) return null;

    // Convert percentage to kg if in percentMaxPull mode
    if (widget.session.trainingProfileSnapshot.targetPowerMode == 'percentMaxPull') {
      final maxValue = repSnapshot.type == 'left'
          ? widget.session.deviceSnapshot?.maxLeftKg
          : widget.session.deviceSnapshot?.maxRightKg;

      if (maxValue != null && maxValue > 0) {
        return (maxValue * targetLoad) / 100.0;
      } else {
        return targetLoad; // Fallback if no max pull data
      }
    } else {
      return targetLoad; // Manual mode - already in kg
    }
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
