import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
// import '../../../../shared/widgets/standardized_back_button.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../domain/services/temporal_data_decoder.dart';
import '../providers/temporal_data_providers.dart';

class TemporalDataChartPage extends ConsumerStatefulWidget {
  const TemporalDataChartPage({super.key});

  @override
  ConsumerState<TemporalDataChartPage> createState() => _TemporalDataChartPageState();
}

class _TemporalDataChartPageState extends ConsumerState<TemporalDataChartPage> {
  MaxPullSessionEntity? selectedSession;
  
  @override
  void initState() {
    super.initState();
    // Auto-select first session with temporal data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sessions = ref.read(maxPullSessionsProvider).value ?? [];
      if (sessions.isNotEmpty) {
        // Try to find a session with temporal data, otherwise use first session
        final sessionWithData = sessions.where((s) => s.temporalDataBlob != null).isNotEmpty
            ? sessions.firstWhere((s) => s.temporalDataBlob != null)
            : sessions.first;
        setState(() {
          selectedSession = sessionWithData;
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
                    'Force Curves Analysis',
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
        // Session selector
        if (sessionsWithData.length > 1)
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

    final temporalDataAsync = ref.watch(temporalDataProvider(session.temporalDataBlob!));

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
    return FutureBuilder<TemporalDataSummary>(
      future: TemporalDataDecoder.getSummary(data, session.temporalDataBlob, session.createdAt),
      builder: (context, snapshot) {
        final summary = snapshot.data ?? TemporalDataSummary.empty();
        
        return Column(
          children: [
            // Summary stats
            _buildSummaryCard(context, session, summary),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            
            // Chart
            Expanded(child: _buildChart(context, data)),
          ],
        );
      },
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
                    color: Colors.blue,
                  ),
                ),
                Expanded(
                  child: _buildSummaryItem(
                    context,
                    'Max Right',
                    summary.maxRight != null ? '${summary.maxRight!.toStringAsFixed(1)}kg' : 'N/A',
                    Icons.trending_up,
                    color: Colors.red,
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
    final leftData = data.where((d) => d.hand == HandSelection.left).toList();
    final rightData = data.where((d) => d.hand == HandSelection.right).toList();
    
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
                _buildLegendItem(context, 'Left Hand', Colors.blue),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                _buildLegendItem(context, 'Right Hand', Colors.red),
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
                  lineBarsData: [
                    if (leftData.isNotEmpty)
                      LineChartBarData(
                        spots: leftData.map((d) => FlSpot(d.timestampMs, double.parse(d.force.toStringAsFixed(1)))).toList(),
                        isCurved: false,
                        color: Colors.blue,
                        barWidth: 2,
                        dotData: const FlDotData(show: false),
                      ),
                    if (rightData.isNotEmpty)
                      LineChartBarData(
                        spots: rightData.map((d) => FlSpot(d.timestampMs, double.parse(d.force.toStringAsFixed(1)))).toList(),
                        isCurved: false,
                        color: Colors.red,
                        barWidth: 2,
                        dotData: const FlDotData(show: false),
                      ),
                  ],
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