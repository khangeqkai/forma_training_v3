import 'package:flutter/material.dart';

import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/strings.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';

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
          border: Border.all(color: primary.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(AppBorderRadius.large),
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
          color: selected ? AppColors.handActiveEnd : null,
          padding: EdgeInsets.symmetric(
            horizontal:
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
          ),
          child: Text(
            label,
            style: selected
                ? InsightText.onGold(context)
                    .copyWith(fontWeight: FontWeight.w600)
                : InsightText.label(context),
          ),
        ),
      ),
    );
  }
}
