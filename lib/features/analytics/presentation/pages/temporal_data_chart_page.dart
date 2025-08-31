import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
// import '../../../../shared/widgets/standardized_back_button.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';
import '../../domain/models/temporal_force_data.dart';
import '../providers/temporal_data_providers.dart';

/// Helper class to hold chart segment data with hand info
class _ChartSegment {
  final List<FlSpot> spots;
  final bool isLeft;
  
  _ChartSegment(this.spots, this.isLeft);
}

class TemporalDataChartPage extends ConsumerStatefulWidget {
  final String? sessionId;
  
  const TemporalDataChartPage({super.key, this.sessionId});

  @override
  ConsumerState<TemporalDataChartPage> createState() => _TemporalDataChartPageState();
}

class _TemporalDataChartPageState extends ConsumerState<TemporalDataChartPage> {
  MaxPullSessionEntity? selectedSession;
  
  @override
  void initState() {
    super.initState();
    // Select specific session if provided, otherwise auto-select first session with temporal data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sessions = ref.read(maxPullSessionsProvider).value ?? [];
      if (sessions.isNotEmpty) {
        MaxPullSessionEntity? sessionToSelect;
        
        if (widget.sessionId != null) {
          // Try to find the specific session by ID
          try {
            sessionToSelect = sessions.firstWhere((s) => s.id == widget.sessionId);
          } catch (e) {
            // Session not found, fall back to auto-selection
            sessionToSelect = null;
          }
        }
        
        // If no specific session found or no sessionId provided, auto-select
        if (sessionToSelect == null && sessions.isNotEmpty) {
          final sessionsWithData = sessions.where((s) => s.temporalDataBlob != null);
          sessionToSelect = sessionsWithData.isNotEmpty
              ? sessionsWithData.first
              : sessions.first;
        }
        
        setState(() {
          selectedSession = sessionToSelect;
        });
      }
      // If no sessions, selectedSession remains null and will show empty state
    });
  }

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(maxPullSessionsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent)),

                  // Title
                  Text(
                    widget.sessionId != null ? 'Session Analysis' : 'Force Curves Analysis',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: Theme.of(context).textTheme.headlineSmall!.fontSize! *
                          ResponsiveUtils.responsiveFontScale(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                  // Content
                  Expanded(
                    child: sessionsAsync.when(
                      data: (sessions) => _buildContent(context, sessions),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (error, stack) => _buildError(context, error.toString()),
                    ),
                  ),
                ],
              ),
            ),
            
            // Back button
            Positioned(
              left: 0,
              bottom: 0,
              child: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<MaxPullSessionEntity> sessions) {
    final sessionsWithData = sessions.where((s) => s.temporalDataBlob != null).toList();
    
    if (sessionsWithData.isEmpty) {
      return _buildEmptyState(context);
    }

    return Column(
      children: [
        // Session selector - only show if no specific session provided and multiple sessions exist
        if (widget.sessionId == null && sessionsWithData.length > 1)
          _buildSessionSelector(context, sessionsWithData),
        
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        
        // Chart and data
        Expanded(
          child: selectedSession != null
              ? _buildSessionChart(context, selectedSession!)
              : const Center(child: Text('Select a session to view data')),
        ),
      ],
    );
  }

  Widget _buildSessionSelector(BuildContext context, List<MaxPullSessionEntity> sessions) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Session',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: sessions.length,
                itemBuilder: (context, index) {
                  final session = sessions[index];
                  final isSelected = selectedSession?.id == session.id;
                  
                  return Padding(
                    padding: EdgeInsets.only(
                      right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                    ),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text(_getSessionLabel(session, index)),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            selectedSession = session;
                          });
                        }
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionChart(BuildContext context, MaxPullSessionEntity session) {
    if (session.temporalDataBlob == null) {
      return const Center(child: Text('No temporal data available for this session'));
    }

    final blobHash = session.temporalDataBlob!.hashCode.toString();
    final temporalDataAsync = ref.watch(temporalDataProvider(blobHash));

    return temporalDataAsync.when(
      data: (data) => _buildChartWithData(context, session, data),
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
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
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

  Widget _buildChartWithData(
    BuildContext context,
    MaxPullSessionEntity session,
    List<TemporalForceData> data,
  ) {
    // Calculate summary directly from data to avoid rebuild loop
    final summary = TemporalDataSummary(
      totalDataPoints: data.length,
      leftDataPoints: data.where((d) => d.hand == HandSelection.left && d.force > 0).length,
      rightDataPoints: data.where((d) => d.hand == HandSelection.right && d.force > 0).length,
      maxLeft: data.where((d) => d.hand == HandSelection.left && d.force > 0).isEmpty 
          ? null 
          : data.where((d) => d.hand == HandSelection.left).map((d) => d.force).reduce((a, b) => a > b ? a : b),
      maxRight: data.where((d) => d.hand == HandSelection.right && d.force > 0).isEmpty 
          ? null 
          : data.where((d) => d.hand == HandSelection.right).map((d) => d.force).reduce((a, b) => a > b ? a : b),
      avgLeft: data.where((d) => d.hand == HandSelection.left && d.force > 0).isEmpty 
          ? null 
          : data.where((d) => d.hand == HandSelection.left && d.force > 0).map((d) => d.force).reduce((a, b) => a + b) / data.where((d) => d.hand == HandSelection.left && d.force > 0).length,
      avgRight: data.where((d) => d.hand == HandSelection.right && d.force > 0).isEmpty 
          ? null 
          : data.where((d) => d.hand == HandSelection.right && d.force > 0).map((d) => d.force).reduce((a, b) => a + b) / data.where((d) => d.hand == HandSelection.right && d.force > 0).length,
      durationMs: data.isNotEmpty ? data.last.timestampMs : 0.0,
      restPeriods: [], // Skip rest period calculation to avoid re-decoding
      totalRestSeconds: 0,
      effortPeriods: 1,
    );
    
    return Column(
      children: [
        // Summary stats
        _buildSummaryCard(context, session, summary),
        
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        
        // Chart
        Expanded(child: _buildChart(context, data)),
      ],
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    MaxPullSessionEntity session,
    TemporalDataSummary summary,
  ) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    context,
                    'Duration',
                    summary.formattedDuration,
                    Icons.access_time,
                  ),
                ),
                Expanded(
                  child: _buildSummaryItem(
                    context,
                    'Data Points',
                    summary.totalDataPoints.toString(),
                    Icons.show_chart,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    context,
                    'Max Left',
                    summary.maxLeft != null ? '${summary.maxLeft!.toStringAsFixed(1)}kg' : 'N/A',
                    Icons.trending_up,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                Expanded(
                  child: _buildSummaryItem(
                    context,
                    'Max Right',
                    summary.maxRight != null ? '${summary.maxRight!.toStringAsFixed(1)}kg' : 'N/A',
                    Icons.trending_up,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    Color? color,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          size: ResponsiveUtils.responsiveIconSize(context, 20),
          color: color ?? Theme.of(context).colorScheme.primary,
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: color ?? Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildChart(BuildContext context, List<TemporalForceData> data) {
    // Create line segments that break at gaps (cleaner visualization)
    final allSegments = _createGapAwareSegments(data);
    
    // Create line bar data for each segment
    final lineBarsData = <LineChartBarData>[];
    
    // Add all segments with appropriate colors
    for (final segment in allSegments) {
      if (segment.spots.isNotEmpty) {
        lineBarsData.add(LineChartBarData(
          spots: segment.spots,
          isCurved: false,
          color: segment.isLeft 
              ? Theme.of(context).colorScheme.primary 
              : Theme.of(context).colorScheme.secondary,
          barWidth: 2,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(show: false),
        ));
      }
    }
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Force Over Time',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            
            // Legend
            Row(
              children: [
                _buildLegendItem(context, 'Left Hand', Theme.of(context).colorScheme.primary),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                _buildLegendItem(context, 'Right Hand', Theme.of(context).colorScheme.secondary),
              ],
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            
            Expanded(
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) => Text(
                          '${value.toInt()}kg',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) => Text(
                          '${(value / 1000).toStringAsFixed(1)}s',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: lineBarsData,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(BuildContext context, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 2,
          color: color,
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
  
  /// Create gap-aware segments that break at zero values
  /// This creates visual gaps in the chart during rest periods
  List<_ChartSegment> _createGapAwareSegments(List<TemporalForceData> data) {
    final segments = <_ChartSegment>[];
    List<FlSpot> currentSegment = [];
    HandSelection? currentHand;
    
    for (final point in data) {
      if (point.force > 0) {
        // Check if we need to start a new segment (hand change)
        if (currentHand != null && currentHand != point.hand) {
          // Hand changed - finish current segment
          if (currentSegment.isNotEmpty) {
            segments.add(_ChartSegment(currentSegment, currentHand == HandSelection.left));
            currentSegment = [];
          }
        }
        
        // Set current hand and add point
        currentHand = point.hand;
        currentSegment.add(FlSpot(
          point.timestampMs,
          double.parse(point.force.toStringAsFixed(1)),
        ));
      } else {
        // Zero force - end current segment (creates gap)
        if (currentSegment.isNotEmpty && currentHand != null) {
          segments.add(_ChartSegment(currentSegment, currentHand == HandSelection.left));
          currentSegment = [];
        }
        // Note: We don't add zero points, which creates visual gaps
      }
    }
    
    // Add any remaining segment
    if (currentSegment.isNotEmpty && currentHand != null) {
      segments.add(_ChartSegment(currentSegment, currentHand == HandSelection.left));
    }
    
    return segments;
  }


  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.timeline,
            size: ResponsiveUtils.responsiveIconSize(context, 64),
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          Text(
            'No Temporal Data Available',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Text(
            'Complete a training session with high-frequency\ndata collection to view detailed force curves',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: ResponsiveUtils.responsiveIconSize(context, 64),
            color: Theme.of(context).colorScheme.error,
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          Text(
            'Error Loading Data',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Text(
            error,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getSessionLabel(MaxPullSessionEntity session, int index) {
    final date = session.createdAt;
    return '${date.month}/${date.day} #${index + 1}';
  }
}