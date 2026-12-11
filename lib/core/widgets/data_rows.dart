import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'insight_widgets.dart';

/// Rows that show data in lists and cards. Each puts the number first: the
/// figure that changes from row to row leads, its label steps back.

/// The one number at the right end of a list row: the value (and unit) on
/// top, a quiet [label] under it, right-aligned so numbers line up down the
/// list. E.g. "45.2 kg / best hand", "14/15 / reps".
class LeadValue extends StatelessWidget {
  const LeadValue({
    super.key,
    required this.value,
    this.unit,
    this.label,
    this.labelColor,
  });

  final String value;
  final String? unit;
  final String? label;

  /// Colour of [label] when it carries a status (e.g. failed in red).
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(children: [
            TextSpan(text: value, style: InsightText.lead(context)),
            if (unit != null)
              TextSpan(text: ' $unit', style: InsightText.unit(context)),
          ]),
          maxLines: 1,
        ),
        if (label != null)
          Text(
            label!,
            maxLines: 1,
            style: labelColor == null
                ? InsightText.quietNumber(context)
                : InsightText.quietNumber(context).copyWith(
                    color: labelColor, fontWeight: AppFontWeight.emphasis),
          ),
      ],
    );
  }
}

/// One row of a share chart: [label] and [count] on a line, then a bar whose
/// length is [count] out of [total]. Every bar chart of shares uses this, so
/// equal bars always mean equal shares.
class ShareBar extends StatelessWidget {
  const ShareBar({
    super.key,
    required this.label,
    required this.count,
    required this.total,
    required this.color,
    this.semanticsLabel,
  });

  final String label;
  final int count;
  final int total;
  final Color color;
  final String? semanticsLabel;

  static const double _barHeight = AppComponentSizes.bar;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final share = total <= 0 ? 0.0 : (count / total).clamp(0.0, 1.0);
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: semanticsLabel != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text('$count', style: InsightText.number(context)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppBorderRadius.xs),
            child: Stack(
              children: [
                Container(
                  height: _barHeight,
                  color: primary.withValues(alpha: AppOpacity.x10),
                ),
                FractionallySizedBox(
                  widthFactor: share,
                  child: Container(height: _barHeight, color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A thin line with a small label in its middle, e.g. "1:00 rest" between
/// two reps. Marks a pause in a list without taking a full row.
class LabelledDivider extends StatelessWidget {
  const LabelledDivider(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final line = Expanded(
      child: Container(
        height: AppBorderWidth.hairline,
        color: primary.withValues(alpha: AppOpacity.x10),
      ),
    );
    return Padding(
      padding: AppEdgeInsets.verticalSm,
      child: Row(
        children: [
          line,
          Padding(
            padding: AppEdgeInsets.horizontalSm,
            child: Text(label, style: InsightText.quietNumber(context)),
          ),
          line,
        ],
      ),
    );
  }
}
