import 'package:flutter/material.dart';

import '../../../../core/constants/training_strings.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';
import '../../../../core/theme/app_theme.dart';

/// "kg | % body wt" switch for the Max Pull chart header.
class MaxPullValueModeToggle extends StatelessWidget {
  const MaxPullValueModeToggle({
    super.key,
    required this.mode,
    required this.isMetric,
    required this.onChanged,
  });

  final MaxPullChartValueMode mode;
  final bool isMetric;
  final ValueChanged<MaxPullChartValueMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Semantics(
      label: MaxPullInsightStrings.valueModeGroupLabel,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: primary.withValues(alpha: AppOpacity.x30)),
          borderRadius: BorderRadius.circular(AppBorderRadius.md),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _segment(
              context,
              isMetric
                  ? MaxPullInsightStrings.valueModeKg
                  : MaxPullInsightStrings.valueModeLbs,
              MaxPullChartValueMode.weight,
            ),
            _segment(context, MaxPullInsightStrings.valueModeBodyWeight,
                MaxPullChartValueMode.percentBodyWeight),
          ],
        ),
      ),
    );
  }

  Widget _segment(
      BuildContext context, String label, MaxPullChartValueMode value) {
    final selected = mode == value;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: () => onChanged(value),
        child: Container(
          color: selected ? AppColors.gold700 : null,
          padding: const EdgeInsets.symmetric(
            horizontal:
                AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Text(
            label,
            style: selected
                ? InsightText.onGold(context)
                    .copyWith(fontWeight: AppFontWeight.emphasis)
                : InsightText.label(context),
          ),
        ),
      ),
    );
  }
}
