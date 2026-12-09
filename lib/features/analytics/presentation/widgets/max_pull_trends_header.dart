import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/unit_conversion_service.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/strings.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../domain/entities/max_pull_trend_entity.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../domain/services/max_pull_trend_metric_picker.dart';
import '../controllers/session_filter_controller.dart';
import '../providers/max_pull_trend_providers.dart';

/// Analytics, Max pull filter: how peak force and early rate of force
/// development moved over the latest tests on one device.
class MaxPullTrendsHeader extends ConsumerStatefulWidget {
  const MaxPullTrendsHeader({super.key});

  @override
  ConsumerState<MaxPullTrendsHeader> createState() =>
      _MaxPullTrendsHeaderState();
}

class _MaxPullTrendsHeaderState extends ConsumerState<MaxPullTrendsHeader> {
  HandSelection _hand = HandSelection.left;

  @override
  Widget build(BuildContext context) {
    final deviceId = ref.watch(sessionFilterControllerProvider).deviceId;
    final trend = ref.watch(maxPullTrendProvider(deviceId));
    final isMetric = ref.watch(profileControllerProvider).isMetricUnits;

    return trend.when(
      loading: () => InsightCard(
        title: TrendInsightStrings.trendsTitle,
        child: Text(TrendInsightStrings.trendsWorking,
            style: InsightText.label(context)),
      ),
      error: (error, _) => InsightCard(
        title: TrendInsightStrings.trendsTitle,
        child: Text(TrendInsightStrings.trendsError(error),
            style: InsightText.body(context)),
      ),
      // No tests on any device: the list below already says so.
      data: (trend) => trend == null
          ? const SizedBox.shrink()
          : _content(context, trend, isMetric),
    );
  }

  Widget _content(
      BuildContext context, MaxPullTrendEntity trend, bool isMetric) {
    const picker = MaxPullTrendMetricPicker();
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);
    final peak = picker.series(trend.points, _hand, TrendMetric.peak);
    final rfd100 = picker.series(trend.points, _hand, TrendMetric.rfd100);
    final rfd200 = picker.series(trend.points, _hand, TrendMetric.rfd200);
    final disagree = picker.peakAndRfdDisagree(peak, rfd100);
    final peakChange = picker.change(peak);

    final subtitle = trend.deviceName == null
        ? null
        : TrendInsightStrings.trendsSubtitle(
            trend.deviceName!, trend.testCount);

    return InsightCard(
      title: TrendInsightStrings.trendsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (subtitle != null)
            Text(subtitle, style: InsightText.label(context)),
          SizedBox(height: gap),
          InsightHandBoxes(
            emphasise: _hand == HandSelection.left ? 0 : 1,
            onTapLeft: () => setState(() => _hand = HandSelection.left),
            onTapRight: () => setState(() => _hand = HandSelection.right),
            leftLabel: TrendInsightStrings.trendsLeft,
            rightLabel: TrendInsightStrings.trendsRight,
            left:
                _handBox(context, picker, trend, HandSelection.left, isMetric),
            right:
                _handBox(context, picker, trend, HandSelection.right, isMetric),
          ),
          SizedBox(height: gap),
          if (peak.length < 2)
            Text(TrendInsightStrings.trendsNeedTwo,
                style: InsightText.body(context))
          else ...[
            if (disagree == true && peakChange != null)
              Padding(
                padding: EdgeInsets.only(bottom: gap),
                child: Text(
                  peakChange < 0
                      ? TrendInsightStrings.trendsFasterLower
                      : TrendInsightStrings.trendsSlowerHigher,
                  style: InsightText.body(context),
                ),
              ),
            _row(context, picker, TrendInsightStrings.trendsPeak, peak,
                isMetric ? 'kg' : 'lbs', isMetric, 1),
            _row(context, picker, TrendInsightStrings.trendsRfd100, rfd100,
                isMetric ? 'kg/s' : 'lbs/s', isMetric, 0),
            _row(context, picker, TrendInsightStrings.trendsRfd200, rfd200,
                isMetric ? 'kg/s' : 'lbs/s', isMetric, 0),
          ],
          if (trend.unreadableCount > 0) ...[
            SizedBox(height: gap),
            Text(TrendInsightStrings.trendsUnreadable(trend.unreadableCount),
                style: InsightText.label(context)),
          ],
        ],
      ),
    );
  }

  List<Widget> _handBox(BuildContext context, MaxPullTrendMetricPicker picker,
      MaxPullTrendEntity trend, HandSelection hand, bool isMetric) {
    final peak = picker.series(trend.points, hand, TrendMetric.peak);
    final selected = hand == _hand;
    final labelStyle =
        selected ? InsightText.onGold(context) : InsightText.label(context);
    return [
      Text(
        hand == HandSelection.left
            ? TrendInsightStrings.trendsLeft
            : TrendInsightStrings.trendsRight,
        style: labelStyle,
      ),
      if (peak.isEmpty)
        Text(TrendInsightStrings.trendsNeedTwo, style: labelStyle)
      else
        InsightValue(
          value: _display(peak.last, isMetric).toStringAsFixed(1),
          unit: isMetric ? 'kg' : 'lbs',
        ),
    ];
  }

  Widget _row(
      BuildContext context,
      MaxPullTrendMetricPicker picker,
      String label,
      List<double> values,
      String unit,
      bool isMetric,
      int decimals) {
    final pad = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);
    final change = picker.change(values);
    final divider =
        Theme.of(context).colorScheme.primary.withValues(alpha: 0.12);
    return Container(
      padding: EdgeInsets.symmetric(vertical: pad),
      decoration:
          BoxDecoration(border: Border(top: BorderSide(color: divider))),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: InsightText.label(context)),
                if (values.isEmpty)
                  Text(TrendInsightStrings.trendsNeedTwo,
                      style: InsightText.body(context))
                else
                  InsightValue(
                    value: _display(values.last, isMetric)
                        .toStringAsFixed(decimals),
                    unit: unit,
                  ),
                if (change != null)
                  Text(
                    TrendInsightStrings.trendsChange(_percent(change)),
                    style: change > 0
                        ? InsightText.accent(context)
                        : InsightText.label(context),
                  ),
              ],
            ),
          ),
          SizedBox(
            width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxxl) +
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl),
            child: InsightSparkline(
              values: values.map((v) => _display(v, isMetric)).toList(),
              height: AppSpacing.xl + AppSpacing.sm,
              semanticsLabel: label,
            ),
          ),
        ],
      ),
    );
  }

  double _display(double kg, bool isMetric) =>
      isMetric ? kg : UnitConversionService.kgToLbs(kg);

  String _percent(double fraction) {
    final pct = (fraction * 100).round();
    return pct > 0 ? '+$pct%' : '$pct%';
  }
}
