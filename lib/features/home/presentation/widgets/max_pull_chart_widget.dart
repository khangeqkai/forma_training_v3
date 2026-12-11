import 'package:flutter/material.dart';
import '../../../../core/widgets/first_sync_notice.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../controllers/max_pull_chart_controller.dart';
import 'max_pull_chart_settings_dialog.dart';
import 'max_pull_line_chart.dart';
import 'max_pull_value_mode_toggle.dart';
import '../../../../core/theme/app_theme.dart';
import '../home_strings.dart';
import '../../../../core/widgets/insight_widgets.dart';
import 'home_card_controls.dart';
import 'chart_load_error.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

class MaxPullChartWidget extends ConsumerWidget {
  const MaxPullChartWidget({super.key});

  /// Height of the chart area, kept the same while loading, empty or drawn.
  static const double _chartHeight = 240;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(maxPullChartControllerProvider);
    final isMetric = ref.watch(profileControllerProvider).isMetricUnits;
    final controller = ref.read(maxPullChartControllerProvider.notifier);

    return InsightCard(
      title: HomeStrings.maxPull,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.availableDevices.isNotEmpty)
            HomeDevicePicker(
              devices: state.availableDevices,
              selectedId: state.selectedDeviceId,
              onChanged: controller.setSelectedDevice,
            ),
          HomeSettingsButton(
            onPressed: () => showGlassDialog(
              context: context,
              builder: (context) => const MaxPullChartSettingsDialog(),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MaxPullValueModeToggle(
            mode: state.valueMode,
            isMetric: isMetric,
            onChanged: controller.setValueMode,
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          SizedBox(
            height:
                ResponsiveUtils.responsiveSpacing(context, _chartHeight),
            child: state.isLoading
                ? const Center(child: HomeCardSpinner())
                : state.hasError
                    ? _buildErrorState(context, ref, state.error!)
                    : !state.hasDeviceSelected
                        ? _buildNoDeviceSelectedState(context)
                        : state.hasData
                            ? MaxPullLineChart(
                                chartData: state.chartData!,
                                isMetric: isMetric,
                                valueMode: state.valueMode,
                              )
                            : _buildNoDataState(context),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, WidgetRef ref, String error) {
    return FirstSyncGate(
      compact: true,
      error: error,
      child: ChartLoadError(
        error: error,
        onRetry: () => ref.invalidate(maxPullChartControllerProvider),
      ),
    );
  }


  Widget _buildNoDeviceSelectedState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.devices_other,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x40),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Text(
            HomeStrings.noDevicesSelected,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: AppOpacity.x60),
                ),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            HomeStrings.chooseDeviceAbove,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: AppOpacity.x50),
                ),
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
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x40),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            HomeStrings.noTrainingData,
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
}
