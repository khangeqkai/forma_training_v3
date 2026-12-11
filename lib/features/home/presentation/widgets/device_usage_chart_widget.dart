import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/data_rows.dart';
import '../../../../core/widgets/first_sync_notice.dart';
import '../../../../core/widgets/glass_dialog_route.dart';
import '../../../../core/widgets/insight_placeholder.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../controllers/device_usage_chart_controller.dart';
import '../home_strings.dart';
import '../states/device_usage_chart_state.dart';
import 'chart_load_error.dart';
import 'device_usage_chart_settings_dialog.dart';
import 'home_card_controls.dart';

/// Home card: how many sessions each device was used for; each bar is that
/// device's share of all sessions.
class DeviceUsageChartWidget extends ConsumerWidget {
  const DeviceUsageChartWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(deviceUsageChartControllerProvider);
    final hasData =
        state.chartData != null && state.chartData!.totalSessions > 0;

    return InsightCard(
      title: HomeStrings.deviceUsage,
      trailing: HomeSettingsButton(
        onPressed: () => showGlassDialog(
          context: context,
          builder: (context) => const DeviceUsageChartSettingsDialog(),
        ),
      ),
      child: ContentSwap(
        child: state.isLoading
            ? const InsightPlaceholder.bars(key: ValueKey('loading'), count: 2)
            : state.hasError
                ? HomeCardPlaceholder(
                    key: const ValueKey('error'),
                    child: _error(ref, state.error!))
                : hasData
                    ? KeyedSubtree(
                        key: const ValueKey('content'),
                        child: _chart(context, state))
                    : HomeCardPlaceholder(
                        key: const ValueKey('empty'),
                        child: _noData(context)),
      ),
    );
  }

  Widget _error(WidgetRef ref, String error) {
    return FirstSyncGate(
      compact: true,
      error: error,
      child: ChartLoadError(
        error: error,
        onRetry: () => ref.invalidate(deviceUsageChartControllerProvider),
      ),
    );
  }

  Widget _noData(BuildContext context) {
    return Text(HomeStrings.noDeviceData, style: InsightText.label(context));
  }

  Widget _chart(BuildContext context, DeviceUsageChartState state) {
    final chartData = state.chartData!;
    const gap = AppSpacing.sm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(HomeStrings.totalSessions(chartData.totalSessions),
            style: InsightText.quietNumber(context)),
        const SizedBox(height: gap),
        for (var i = 0; i < chartData.distribution.length; i++) ...[
          ShareBar(
            label: chartData.distribution[i].deviceName,
            count: chartData.distribution[i].sessionCount,
            total: chartData.totalSessions,
            color: chartData.distribution[i].deviceColor,
          ),
          if (i != chartData.distribution.length - 1) const SizedBox(height: gap),
        ],
      ],
    );
  }
}
