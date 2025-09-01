import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/widgets/consistent_back_button.dart';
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
  ConsumerState<TemporalDataChartPage> createState() =>
      _TemporalDataChartPageState();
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
            sessionToSelect =
                sessions.firstWhere((s) => s.id == widget.sessionId);
          } catch (e) {
            // Session not found, fall back to auto-selection
            sessionToSelect = null;
          }
        }

        // If no specific session found or no sessionId provided, auto-select
        if (sessionToSelect == null && sessions.isNotEmpty) {
          final sessionsWithData =
              sessions.where((s) => s.temporalDataBlob != null);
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

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context)
                    .colorScheme
                    .primaryContainer, // Auth gradient start
                Theme.of(context).colorScheme.secondary, // Auth gradient end
              ],
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.pageContent),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.pageContent)),

                      // Title
                      Text(
                        'Max Pull',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: Theme.of(context)
                                      .textTheme
                                      .headlineSmall!
                                      .fontSize! *
                                  ResponsiveUtils.responsiveFontScale(context),
                              fontWeight: FontWeight.w600,
                            ),
                      ),

                      // Session date/time
                      if (selectedSession != null)
                        Padding(
                          padding: EdgeInsets.only(
                              top: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.xs)),
                          child: Text(
                            _formatSessionDateTime(selectedSession!.createdAt),
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withValues(alpha: 0.8),
                                  fontSize: 16 *
                                      ResponsiveUtils.responsiveFontScale(
                                          context),
                                  fontWeight: FontWeight.w400,
                                ),
                          ),
                        ),

                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.md)),

                      // Tab Bar
                      TabBar(
                        tabs: const [
                          Tab(text: 'General Statistics'),
                          Tab(text: 'Chart'),
                        ],
                        labelColor: Theme.of(context).colorScheme.primary,
                        unselectedLabelColor: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                        indicatorColor: Theme.of(context).colorScheme.primary,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize:
                              14 * ResponsiveUtils.responsiveFontScale(context),
                        ),
                        unselectedLabelStyle: TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize:
                              14 * ResponsiveUtils.responsiveFontScale(context),
                        ),
                      ),

                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.sm)),

                      // Tab Content
                      Expanded(
                        child: sessionsAsync.when(
                          data: (sessions) => TabBarView(
                            children: [
                              _buildGeneralStatistics(context, sessions),
                              _buildChartTab(context, sessions),
                            ],
                          ),
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (error, stack) =>
                              _buildError(context, error.toString()),
                        ),
                      ),
                    ],
                  ),
                ),

                // Standardized back button
                StandardizedBackButton(
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChartTab(
      BuildContext context, List<MaxPullSessionEntity> sessions) {
    final sessionsWithData =
        sessions.where((s) => s.temporalDataBlob != null).toList();

    if (sessionsWithData.isEmpty) {
      return _buildEmptyState(context);
    }

    // Auto-select session if not already selected
    if (selectedSession == null && sessionsWithData.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            selectedSession = widget.sessionId != null
                ? sessionsWithData.firstWhere((s) => s.id == widget.sessionId,
                    orElse: () => sessionsWithData.first)
                : sessionsWithData.first;
          });
        }
      });
    }

    if (selectedSession == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // Just show the chart directly
    return selectedSession!.temporalDataBlob != null
        ? _buildChartOnly(context, selectedSession!)
        : const Center(child: Text('No temporal data available'));
  }

  Widget _buildGeneralStatistics(
      BuildContext context, List<MaxPullSessionEntity> sessions) {
    final sessionsWithData =
        sessions.where((s) => s.temporalDataBlob != null).toList();

    if (sessionsWithData.isEmpty) {
      return _buildEmptyState(context);
    }

    // Auto-select session if not already selected
    if (selectedSession == null && sessionsWithData.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            selectedSession = widget.sessionId != null
                ? sessionsWithData.firstWhere((s) => s.id == widget.sessionId,
                    orElse: () => sessionsWithData.first)
                : sessionsWithData.first;
          });
        }
      });
    }

    if (selectedSession == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        // Session selector - only show if no specific session provided and multiple sessions exist
        if (widget.sessionId == null && sessionsWithData.length > 1)
          _buildSessionSelector(context, sessionsWithData),

        if (widget.sessionId == null && sessionsWithData.length > 1)
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

        // Statistics content
        Expanded(
          child: selectedSession!.temporalDataBlob != null
              ? _buildStatisticsContent(context, selectedSession!)
              : const Center(
                  child: Text('No temporal data available for statistics')),
        ),
      ],
    );
  }

  Widget _buildSessionSelector(
      BuildContext context, List<MaxPullSessionEntity> sessions) {
    return Card(
      color: Colors.transparent,
      elevation: 0,
      child: Padding(
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Session',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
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
                      right: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.sm),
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
            segments.add(_ChartSegment(
                currentSegment, currentHand == HandSelection.left));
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
          segments.add(
              _ChartSegment(currentSegment, currentHand == HandSelection.left));
          currentSegment = [];
        }
        // Note: We don't add zero points, which creates visual gaps
      }
    }

    // Add any remaining segment
    if (currentSegment.isNotEmpty && currentHand != null) {
      segments.add(
          _ChartSegment(currentSegment, currentHand == HandSelection.left));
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
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          Text(
            'No Temporal Data Available',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Text(
            'Complete a training session with high-frequency\ndata collection to view detailed force curves',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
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
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          Text(
            'Error Loading Data',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Text(
            error,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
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

  String _formatSessionDateTime(DateTime dateTime) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];

    final day = dateTime.day.toString().padLeft(2, '0');
    final month = months[dateTime.month - 1];
    final year = dateTime.year;

    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');

    return '$month $day, $year at $hour:$minute';
  }

  Widget _buildChartOnly(BuildContext context, MaxPullSessionEntity session) {
    final blobHash = session.temporalDataBlob!.hashCode.toString();
    final temporalDataAsync = ref.watch(temporalDataProvider(blobHash));

    return temporalDataAsync.when(
      data: (data) => _buildSimplifiedChart(context, data),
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

  Widget _buildSimplifiedChart(
      BuildContext context, List<TemporalForceData> data) {
    if (data.isEmpty) {
      return const Center(child: Text('No data to display'));
    }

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
              ? AppColors.chartLeftHand
              : AppColors.chartRightHand,
          barWidth: 2,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: segment.isLeft
                  ? [
                      AppColors.chartLeftHand.withValues(alpha: 0.3),
                      AppColors.chartLeftHand.withValues(alpha: 0.0)
                    ]
                  : [
                      AppColors.chartRightHand.withValues(alpha: 0.3),
                      AppColors.chartRightHand.withValues(alpha: 0.0)
                    ],
            ),
          ),
        ));
      }
    }

    // Calculate data bounds for scrollable implementation
    final minTime = data.first.timestampMs;
    final maxTime = data.last.timestampMs;
    final totalDurationMs = maxTime - minTime;
    const viewportDurationMs = 1000.0; // 1 second viewport

    // Calculate chart dimensions - make it wide enough for smooth scrolling
    final screenWidth = MediaQuery.of(context).size.width;
    final chartPadding =
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) * 2;
    final availableWidth =
        screenWidth - chartPadding - 40; // 40 for Y-axis labels

    // Calculate total chart width based on data duration
    final chartWidth = totalDurationMs > viewportDurationMs
        ? (availableWidth * (totalDurationMs / viewportDurationMs))
            .clamp(availableWidth * 2, double.infinity)
        : availableWidth;

    // Calculate safe area for bottom back button
    final isSmallScreen = screenWidth < 360;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final backButtonSpace =
        bottomPadding + 8.0 + (isSmallScreen ? 45.0 : 50.0) + 16.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) +
            backButtonSpace,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: chartWidth,
          child: LineChart(
            LineChartData(
              backgroundColor: Colors.transparent,
              gridData: const FlGridData(
                show: false,
              ),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    interval: 10, // Show every 10kg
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
                    interval: 500, // Show every 0.5 seconds
                    getTitlesWidget: (value, meta) => Text(
                      '${(value / 1000).toStringAsFixed(1)}s',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(
                show: true,
                border: const Border(
                  left: BorderSide(color: Colors.white, width: 1),
                  bottom: BorderSide(color: Colors.white, width: 1),
                  top: BorderSide.none,
                  right: BorderSide.none,
                ),
              ),
              lineBarsData: lineBarsData,
              minX: minTime,
              maxX: maxTime,
              minY: 0,
              maxY: _getMaxForceValue(data),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticsContent(
      BuildContext context, MaxPullSessionEntity session) {
    final blobHash = session.temporalDataBlob!.hashCode.toString();
    final temporalDataAsync = ref.watch(temporalDataProvider(blobHash));

    return temporalDataAsync.when(
      data: (data) => _buildStatisticsWithData(context, session, data),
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
    MaxPullSessionEntity session,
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
          SizedBox(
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
          ),

          const SizedBox(height: 40),

          // Hand Difference Bar
          _buildHandDifferenceBar(context, maxLeft, maxRight),
        ],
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

  Widget _buildHandDifferenceBar(
      BuildContext context, double maxLeft, double maxRight) {
    // Calculate which hand is stronger and by what percentage
    if (maxLeft == 0 && maxRight == 0) {
      return const SizedBox.shrink(); // No data to show
    }

    final bool leftStronger;
    final double percentage;
    final Color strongerHandColor;
    final String strongerHandLabel;

    if (maxLeft > maxRight) {
      leftStronger = true;
      final weaker = maxRight;
      final stronger = maxLeft;
      percentage = weaker == 0 
          ? 100.0 
          : ((stronger - weaker) / weaker * 100).clamp(0.0, 100.0);
      strongerHandColor = AppColors.chartLeftHand;
      strongerHandLabel = 'Left hand stronger';
    } else if (maxRight > maxLeft) {
      leftStronger = false;
      final weaker = maxLeft;
      final stronger = maxRight;
      percentage = weaker == 0 
          ? 100.0 
          : ((stronger - weaker) / weaker * 100).clamp(0.0, 100.0);
      strongerHandColor = AppColors.chartRightHand;
      strongerHandLabel = 'Right hand stronger';
    } else {
      // Equal strength
      leftStronger = true;
      percentage = 0.0;
      strongerHandColor = Colors.grey;
      strongerHandLabel = 'Equal strength';
    }

    return SizedBox(
      height: 104,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(
                context, AppBorderRadius.card)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            decoration: BoxDecoration(
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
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
              padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    strongerHandLabel,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: strongerHandColor,
                          fontWeight: FontWeight.w600,
                        ),
                  ),

                  SizedBox(
                      height: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.sm)),

                  // Horizontal difference bar
                  Container(
                    height: 16,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey.withValues(alpha: 0.2),
                    ),
                    child: Stack(
                      children: [
                        // Center line
                        Positioned.fill(
                          child: Center(
                            child: Container(
                              width: 1,
                              color: Colors.white.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                        // Strength difference bar extending from center
                        if (percentage > 0)
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final halfWidth = constraints.maxWidth / 2;
                              final barWidth = (percentage / 100) * halfWidth;
                              
                              
                              return Positioned.fill(
                                child: Row(
                                  children: [
                                    // Left half (for left stronger bars)
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: leftStronger
                                            ? Container(
                                                width: barWidth,
                                                decoration: BoxDecoration(
                                                  borderRadius: const BorderRadius.only(
                                                    topLeft: Radius.circular(8),
                                                    bottomLeft: Radius.circular(8),
                                                  ),
                                                  color: strongerHandColor,
                                                ),
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                    ),
                                    // Center divider (invisible)
                                    const SizedBox(width: 1),
                                    // Right half (for right stronger bars) 
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: !leftStronger
                                            ? Container(
                                                width: barWidth,
                                                decoration: BoxDecoration(
                                                  borderRadius: const BorderRadius.only(
                                                    topRight: Radius.circular(8),
                                                    bottomRight: Radius.circular(8),
                                                  ),
                                                  color: strongerHandColor,
                                                ),
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),

                  SizedBox(
                      height: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.xs)),

                  Text(
                    '${percentage.toStringAsFixed(1)}% difference',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }


  double _getMaxForceValue(List<TemporalForceData> data) {
    if (data.isEmpty) return 100.0;

    final maxForce = data.map((d) => d.force).reduce((a, b) => a > b ? a : b);
    // Add 10% padding above max value, minimum 10kg more
    return (maxForce * 1.1).clamp(maxForce + 10, double.infinity);
  }
}
