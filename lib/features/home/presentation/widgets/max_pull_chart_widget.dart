import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../controllers/max_pull_chart_controller.dart';
import '../states/max_pull_chart_state.dart';
import 'max_pull_chart_settings_dialog.dart';
import 'max_pull_line_chart.dart';
import 'max_pull_value_mode_toggle.dart';
import '../../../../core/theme/app_theme.dart';
import '../home_strings.dart';

class MaxPullChartWidget extends ConsumerWidget {
  const MaxPullChartWidget({super.key});

  String _getTitle(MaxPullChartState state) {
    if (state.selectedDeviceId == null || state.availableDevices.isEmpty) {
      return 'Max Pull Chart';
    }

    final selectedDevice = state.availableDevices
        .where((device) => device.id == state.selectedDeviceId)
        .firstOrNull;
    if (selectedDevice == null) return 'Max Pull Chart';

    return 'Max ${selectedDevice.nickname}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(maxPullChartControllerProvider);
    final profileState = ref.watch(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;

    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(AppBorderRadius.md),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: AppOpacity.x30),
            width: 1,
          ),
        ),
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
                  Expanded(
                    child: Text(
                      _getTitle(state),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  MaxPullValueModeToggle(
                    mode: state.valueMode,
                    isMetric: isMetric,
                    onChanged: (mode) => ref
                        .read(maxPullChartControllerProvider.notifier)
                        .setValueMode(mode),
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
                            const MaxPullChartSettingsDialog(),
                      );
                    },
                  ),
                ],
              ),

              // Device dropdown
              if (state.availableDevices.isNotEmpty) ...[
                SizedBox(
                  height:
                      ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.sm),
                    vertical: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.xs),
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surface
                        .withValues(alpha: AppOpacity.x30),
                    borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                    border: Border.all(
                      color: Theme.of(context)
                          .colorScheme
                          .outline
                          .withValues(alpha: AppOpacity.x30),
                      width: 1,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: state.selectedDeviceId,
                      hint: Text(
                        HomeStrings.chooseDevice,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                      ),
                      isExpanded: true,
                      isDense: true,
                      dropdownColor: Theme.of(context).colorScheme.surface,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: Theme.of(context).colorScheme.primary,
                        size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                      ),
                      items: state.availableDevices.map((device) {
                        return DropdownMenuItem<String>(
                          value: device.id,
                          child: Row(
                            children: [
                              Container(
                                width: AppSpacing.sm,
                                height: AppSpacing.sm,
                                decoration: BoxDecoration(
                                  color: device.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(
                                width: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.xs),
                              ),
                              Expanded(
                                child: Text(
                                  device.displayString,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (String? newDeviceId) {
                        if (newDeviceId != null) {
                          ref
                              .read(maxPullChartControllerProvider.notifier)
                              .setSelectedDevice(newDeviceId);
                        }
                      },
                    ),
                  ),
                ),
                SizedBox(
                  height:
                      ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                ),
              ],

              // Chart content
              Expanded(
                child: state.isLoading
                    ? _buildLoadingState(context)
                    : state.hasError
                        ? _buildErrorState(context, state.error!)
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
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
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
            HomeStrings.tapSettingsToSelectDevices,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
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
