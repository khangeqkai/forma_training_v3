import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'motion/chart_reveal.dart';

/// Labelled columns that compare a few slots (parts of the day, weekdays),
/// with the [highlight] column in gold. Bars are scaled from the lowest
/// value to the highest, so small differences still read; a slot with no
/// value (null) shows its label over an empty column. The bars rise from
/// the baseline as their page comes alive ([ChartReveal]).
class InsightColumnBars extends StatelessWidget {
  const InsightColumnBars({
    super.key,
    required this.values,
    required this.labels,
    required this.highlight,
    this.height = AppComponentSizes.miniChart,
    this.semanticsLabel,
  }) : assert(values.length == labels.length);

  final List<double?> values;
  final List<String> labels;
  final int highlight;
  final double height;
  final String? semanticsLabel;

  /// The lowest value's bar, as a share of the tallest.
  static const double _shortestBar = 0.3;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final gold = Theme.of(context).colorScheme.tertiary;
    final label = Theme.of(context).textTheme.bodySmall;
    final shown = values.whereType<double>();
    final low = shown.isEmpty ? 0.0 : shown.reduce((a, b) => a < b ? a : b);
    final high = shown.isEmpty ? 0.0 : shown.reduce((a, b) => a > b ? a : b);
    double share(double value) => high == low
        ? 1
        : _shortestBar + (1 - _shortestBar) * (value - low) / (high - low);

    return Semantics(
      label: semanticsLabel,
      excludeSemantics: semanticsLabel != null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height:
                          height,
                      child: ChartReveal(
                        axis: Axis.vertical,
                        child: Align(
                        alignment: Alignment.bottomCenter,
                        child: values[i] == null
                            ? const SizedBox.shrink()
                            : FractionallySizedBox(
                                heightFactor: share(values[i]!),
                                widthFactor: 1,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: i == highlight
                                        ? gold
                                        : primary.withValues(
                                            alpha: AppOpacity.x30),
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(AppBorderRadius.xs),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      labels[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: label?.copyWith(
                        color: i == highlight
                            ? gold
                            : primary.withValues(alpha: AppOpacity.x70),
                        fontWeight:
                            i == highlight ? AppFontWeight.emphasis : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
