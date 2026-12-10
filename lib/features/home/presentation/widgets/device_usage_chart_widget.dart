import 'package:flutter/material.dart';
import '../../../../core/widgets/first_sync_notice.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/device_usage_chart_controller.dart';
import 'device_usage_chart_settings_dialog.dart';
import '../../../../core/theme/app_theme.dart';
import '../home_strings.dart';
import '../../../../core/widgets/glass_card.dart';

class DeviceUsageChartWidget extends ConsumerWidget {
  const DeviceUsageChartWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(deviceUsageChartControllerProvider);

    // Calculate dynamic height based on number of devices
    final deviceCount = state.chartData?.distribution.length ?? 0;
    final hasData = state.chartData != null && state.chartData!.totalSessions > 0;

    // Base height for header + padding + total sessions text
    const baseHeight = 120.0;
    // Height per device item (label + bar + spacing)
    const itemHeight = 48.0;
    // Min height when no data or loading
    const minHeight = 200.0;
    // Max height to prevent excessive scrolling
    const maxHeight = 500.0;

    final calculatedHeight = hasData
        ? (baseHeight + (deviceCount * itemHeight)).clamp(minHeight, maxHeight)
        : minHeight;

    return GlassCard(
      height: calculatedHeight,
      child: Padding(
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Chart header with settings icon
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  HomeStrings.deviceUsage,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.settings,
                    color: Theme.of(context).colorScheme.primary,
                    size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) =>
                          const DeviceUsageChartSettingsDialog(),
                    );
                  },
                ),
              ],
            ),

            // Chart content
            Expanded(
              child: state.isLoading
                  ? _buildLoadingState(context)
                  : state.hasError
                      ? _buildErrorState(context, state.error!)
                      : state.chartData != null && state.chartData!.totalSessions > 0
                          ? _buildChart(context, state)
                          : _buildNoDataState(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: SizedBox(
        width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
        height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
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
    return FirstSyncGate(
      compact: true,
      error: error,
      child: _buildLoadErrorState(context, error),
    );
  }

  Widget _buildLoadErrorState(BuildContext context, String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
            color: Theme.of(context).colorScheme.error,
          ),
          SizedBox(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            HomeStrings.errorLoadingChart,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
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
            Icons.devices,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x40),
          ),
          SizedBox(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            HomeStrings.noDeviceData,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: AppOpacity.x60),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(BuildContext context, state) {
    final chartData = state.chartData!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Total sessions display
        Padding(
          padding: EdgeInsets.only(
            bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
          ),
          child: Text(
            '${chartData.totalSessions} total sessions',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: AppOpacity.x70),
                ),
          ),
        ),

        // Horizontal bar chart
        Expanded(
          child: ListView.builder(
            itemCount: chartData.distribution.length,
            itemBuilder: (context, index) {
              final device = chartData.distribution[index];
              final maxCount = chartData.maxCount > 0
                  ? chartData.maxCount.toDouble()
                  : 1.0;
              final percentage = chartData.totalSessions > 0
                  ? (device.sessionCount / chartData.totalSessions) * 100
                  : 0.0;

              return Padding(
                padding: EdgeInsets.only(
                  bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Device label with color indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: AppSpacing.sm,
                                height: AppSpacing.sm,
                                decoration: BoxDecoration(
                                  color: device.deviceColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(
                                width: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.xs),
                              ),
                              Flexible(
                                child: Text(
                                  device.deviceName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(alpha: AppOpacity.x80),
                                      ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.xs),
                        ),
                        Text(
                          '${device.sessionCount} (${percentage.toStringAsFixed(0)}%)',
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: AppOpacity.x60),
                                  ),
                        ),
                      ],
                    ),

                    SizedBox(
                      height:
                          ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                    ),

                    // Horizontal bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                      child: SizedBox(
                        height: AppSpacing.md,
                        child: Stack(
                          children: [
                            // Background
                            Container(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surface
                                  .withValues(alpha: AppOpacity.x20),
                            ),
                            // Bar
                            FractionallySizedBox(
                              widthFactor: device.sessionCount / maxCount,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: device.deviceColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
