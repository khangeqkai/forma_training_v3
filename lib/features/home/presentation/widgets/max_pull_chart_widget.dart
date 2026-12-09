import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/colors.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../controllers/max_pull_chart_controller.dart';
import '../states/max_pull_chart_state.dart';
import 'max_pull_chart_settings_dialog.dart';
import 'max_pull_line_chart.dart';
import 'max_pull_value_mode_toggle.dart';

class MaxPullChartWidget extends ConsumerWidget {
  const MaxPullChartWidget({super.key});

  String _getTitle(MaxPullChartState state) {
    if (state.selectedDeviceId == null || state.availableDevices.isEmpty) {
      return 'Max Pull Chart';
    }

    final selectedDevice = state.availableDevices.firstWhere(
      (device) => device.id == state.selectedDeviceId,
      orElse: () => state.availableDevices.first,
    );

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
          borderRadius: BorderRadius.circular(AppBorderRadius.large),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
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
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w700,
                            fontSize:
                                ResponsiveUtils.responsiveFontScale(context) *
                                    16,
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
                      size: ResponsiveUtils.responsiveIconSize(context, 20),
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
                        .withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Theme.of(context)
                          .colorScheme
                          .outline
                          .withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: state.selectedDeviceId,
                      isExpanded: true,
                      isDense: true,
                      dropdownColor: Theme.of(context).colorScheme.surface,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize:
                                ResponsiveUtils.responsiveFontScale(context) *
                                    12,
                          ),
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: Theme.of(context).colorScheme.primary,
                        size: ResponsiveUtils.responsiveIconSize(context, 20),
                      ),
                      items: state.availableDevices.map((device) {
                        return DropdownMenuItem<String>(
                          value: device.id,
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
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
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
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

  Widget _buildNoDeviceSelectedState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.devices_other,
            size: ResponsiveUtils.responsiveIconSize(context, 32),
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Text(
            'No devices selected',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                  fontSize: ResponsiveUtils.responsiveFontScale(context) * 12,
                ),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            'Tap settings to select devices',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
                  fontSize: ResponsiveUtils.responsiveFontScale(context) * 11,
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
            size: ResponsiveUtils.responsiveIconSize(context, 32),
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            'No training data',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                  fontSize: ResponsiveUtils.responsiveFontScale(context) * 12,
                ),
          ),
        ],
      ),
    );
  }
}
