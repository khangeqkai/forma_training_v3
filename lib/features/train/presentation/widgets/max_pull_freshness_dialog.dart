import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/services/unit_conversion_service.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/component_heights.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/strings.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/services/max_pull_freshness_service.dart';

/// What the athlete chose in [MaxPullFreshnessDialog]. Dismissing the dialog
/// (null) cancels the start.
enum MaxPullFreshnessChoice { testFirst, train }

/// The one load % every work rep of [profile] uses, or null when reps use
/// different loads (then no single target per hand can be shown).
double? uniformWorkLoad(TrainingProfileEntity profile) {
  final loads = profile.sets
      .expand((set) => set.repetitions)
      .where((rep) => rep.type != RepetitionType.rest)
      .map((rep) => rep.targetLoad)
      .toSet();
  if (loads.length != 1) return null;
  return loads.single;
}

/// Shown on Start for a "% of max pull" workout when the best behind its
/// targets is old, or recent tests fall clearly below it.
class MaxPullFreshnessDialog extends StatelessWidget {
  const MaxPullFreshnessDialog({
    super.key,
    required this.freshness,
    required this.deviceName,
    required this.loadPct,
    required this.isMetric,
  });

  final MaxPullFreshness freshness;
  final String deviceName;

  /// Load every work rep uses, in % of max; null when they differ.
  final double? loadPct;
  final bool isMetric;

  String _weight(double kg) {
    final value = isMetric ? kg : UnitConversionService.kgToLbs(kg);
    return '${value.toStringAsFixed(1)} ${isMetric ? 'kg' : 'lbs'}';
  }

  String _pct(double pct) => '${pct.toStringAsFixed(0)}%';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.md);
    final load = loadPct;
    final average = freshness.recentAverageKg;

    return GlassDialog(
      maxWidth: 450,
      maxHeight: MediaQuery.of(context).size.height * 0.9,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(MaxPullInsightStrings.freshnessTitle,
                style: InsightText.title(context)),
            Text(
              load == null
                  ? MaxPullInsightStrings.freshnessBestSubtitle
                  : MaxPullInsightStrings.freshnessSubtitle(
                      _pct(load), deviceName),
              style: InsightText.body(context),
            ),
            SizedBox(height: gap),
            InsightHandBoxes(
              left: _handBox(context, freshness.bestLeft.kg, load),
              right: _handBox(context, freshness.bestRight.kg, load),
            ),
            SizedBox(height: gap),
            Divider(color: colors.primary.withValues(alpha: 0.15)),
            SizedBox(height: gap),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${freshness.daysSinceBest}',
                    style: InsightText.value(context)
                        .copyWith(color: AppColors.insightAccent)),
                SizedBox(
                    width: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.sm)),
                Expanded(
                  child: Text(
                    MaxPullInsightStrings.freshnessDaysSince(
                        DateFormat('d MMM').format(freshness.bestTestedAt)),
                    style: InsightText.body(context),
                  ),
                ),
              ],
            ),
            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            InsightSparkline(
              values: freshness.recentBestHandKg
                  .map(
                      (kg) => isMetric ? kg : UnitConversionService.kgToLbs(kg))
                  .toList(),
              semanticsLabel: MaxPullInsightStrings.freshnessTestsChart,
            ),
            if (average != null) ...[
              SizedBox(
                  height: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.sm)),
              Text(
                MaxPullInsightStrings.freshnessRecentAverage(_weight(average)) +
                    (load == null
                        ? ''
                        : MaxPullInsightStrings.freshnessRecentTarget(
                            _pct(load), _weight(average * load / 100))),
                style: InsightText.body(context),
              ),
            ],
            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            _button(
              context,
              label: MaxPullInsightStrings.freshnessTestFirst,
              filled: true,
              onPressed: () =>
                  Navigator.of(context).pop(MaxPullFreshnessChoice.testFirst),
            ),
            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            _button(
              context,
              label: MaxPullInsightStrings.freshnessTrainWithBest(
                  _weight(freshness.bestKg)),
              filled: false,
              onPressed: () =>
                  Navigator.of(context).pop(MaxPullFreshnessChoice.train),
            ),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(MaxPullInsightStrings.freshnessCancel,
                    style: InsightText.body(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _handBox(BuildContext context, double bestKg, double? load) {
    if (load == null) {
      return [
        InsightValue(value: _number(bestKg), unit: isMetric ? 'kg' : 'lbs'),
        Text(MaxPullInsightStrings.freshnessBestLabel,
            style: InsightText.label(context)),
      ];
    }
    return [
      InsightValue(
          value: _number(bestKg * load / 100), unit: isMetric ? 'kg' : 'lbs'),
      Text(MaxPullInsightStrings.freshnessOfBest(_weight(bestKg)),
          style: InsightText.label(context)),
    ];
  }

  String _number(double kg) =>
      (isMetric ? kg : UnitConversionService.kgToLbs(kg)).toStringAsFixed(1);

  Widget _button(
    BuildContext context, {
    required String label,
    required bool filled,
    required VoidCallback onPressed,
  }) {
    final colors = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppBorderRadius.button));
    const size = Size.fromHeight(AppComponentHeights.buttonLarge);
    return SizedBox(
      width: double.infinity,
      child: filled
          ? FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.handActiveEnd,
                foregroundColor: colors.primary,
                minimumSize: size,
                shape: shape,
              ),
              child: Text(label,
                  style: InsightText.body(context)
                      .copyWith(fontWeight: FontWeight.w600)),
            )
          : OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                minimumSize: size,
                shape: shape,
                side: BorderSide(color: colors.primary.withValues(alpha: 0.5)),
              ),
              child: Text(label, style: InsightText.body(context)),
            ),
    );
  }
}
