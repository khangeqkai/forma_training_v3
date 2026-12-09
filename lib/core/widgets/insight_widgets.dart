import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../theme/border_radius.dart';
import '../theme/colors.dart';
import '../theme/responsive_helpers.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

/// Shared building blocks for the training insight cards (session overview,
/// Home, Analytics), so they share one look: one big number, a quiet shape,
/// and hand boxes whose position is the hand (left box = left hand).

/// Card surface used on Home and for insight blocks.
class InsightCard extends StatelessWidget {
  const InsightCard(
      {super.key, required this.child, this.title, this.trailing});

  final Widget child;
  final String? title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(AppBorderRadius.large),
        border: Border.all(
          color: colors.outline.withValues(alpha: 0.3),
          width: AppBorderWidth.hairline,
        ),
      ),
      padding: EdgeInsets.all(
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null || trailing != null) ...[
            Row(
              children: [
                if (title != null)
                  Expanded(
                      child: Text(title!, style: InsightText.title(context))),
                if (trailing != null) trailing!,
              ],
            ),
            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          ],
          child,
        ],
      ),
    );
  }
}

/// Text styles for insight cards, on the 8-point type grid.
class InsightText {
  const InsightText._();

  static TextStyle _base(BuildContext context, double size, double height,
      {FontWeight weight = FontWeight.w400, Color? color}) {
    final theme = Theme.of(context);
    return (theme.textTheme.bodyMedium ?? const TextStyle()).copyWith(
      fontSize: size * ResponsiveUtils.responsiveFontScale(context),
      height: height,
      fontWeight: weight,
      color: color ?? theme.colorScheme.primary,
    );
  }

  /// Card title.
  static TextStyle title(BuildContext context) =>
      _base(context, GridTypography.size16, GridTypography.height16,
          weight: FontWeight.w700);

  /// Small grey label or caption.
  static TextStyle label(BuildContext context) =>
      _base(context, GridTypography.size12, GridTypography.height12,
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.75));

  /// Small text on a gold hand box.
  static TextStyle onGold(BuildContext context) =>
      _base(context, GridTypography.size12, GridTypography.height12);

  /// Body sentence.
  static TextStyle body(BuildContext context) =>
      _base(context, GridTypography.size14, GridTypography.height14);

  /// Small accent text (gold).
  static TextStyle accent(BuildContext context) =>
      _base(context, GridTypography.size12, GridTypography.height12,
          weight: FontWeight.w600, color: AppColors.insightAccent);

  /// The one big number of a card.
  static TextStyle hero(BuildContext context) =>
      _base(context, GridTypography.size48, GridTypography.height48,
          weight: FontWeight.w700);

  /// A number inside a hand box or row.
  static TextStyle value(BuildContext context) =>
      _base(context, GridTypography.size28, GridTypography.height28,
          weight: FontWeight.w700);

  /// Unit after a number.
  static TextStyle unit(BuildContext context) =>
      _base(context, GridTypography.size14, GridTypography.height14,
          weight: FontWeight.w500);
}

/// A number with its unit, e.g. "34.1 kg".
class InsightValue extends StatelessWidget {
  const InsightValue({
    super.key,
    required this.value,
    this.unit,
    this.hero = false,
  });

  final String value;
  final String? unit;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final style = hero ? InsightText.hero(context) : InsightText.value(context);
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: value, style: style),
        if (unit != null)
          TextSpan(text: ' $unit', style: InsightText.unit(context)),
      ]),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Two boxes side by side: the left box is the left hand, the right box the
/// right hand. [emphasise] fills one in gold to draw the eye to it.
class InsightHandBoxes extends StatelessWidget {
  const InsightHandBoxes({
    super.key,
    required this.left,
    required this.right,
    this.emphasise,
    this.onTapLeft,
    this.onTapRight,
    this.leftLabel,
    this.rightLabel,
  });

  final List<Widget> left;
  final List<Widget> right;

  /// 0 = left box, 1 = right box, null = neither.
  final int? emphasise;

  /// When set, the box becomes a button (e.g. to pick a hand).
  final VoidCallback? onTapLeft;
  final VoidCallback? onTapRight;

  /// Screen-reader names for tappable boxes.
  final String? leftLabel;
  final String? rightLabel;

  @override
  Widget build(BuildContext context) {
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
              child: _tappable(_box(context, left, emphasise == 0), onTapLeft,
                  leftLabel, emphasise == 0)),
          SizedBox(width: gap),
          Expanded(
              child: _tappable(_box(context, right, emphasise == 1), onTapRight,
                  rightLabel, emphasise == 1)),
        ],
      ),
    );
  }

  Widget _tappable(
      Widget box, VoidCallback? onTap, String? label, bool selected) {
    if (onTap == null) return box;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppBorderRadius.large),
          child: box,
        ),
      ),
    );
  }

  Widget _box(BuildContext context, List<Widget> children, bool gold) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      padding: EdgeInsets.all(
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
      decoration: BoxDecoration(
        gradient: gold
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.handActiveStart, AppColors.handActiveEnd],
              )
            : null,
        color: gold ? null : primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppBorderRadius.large),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

/// A quiet line of values over time; the last point is drawn in gold.
class InsightSparkline extends StatelessWidget {
  const InsightSparkline({
    super.key,
    required this.values,
    this.height = AppSpacing.xxxl,
    this.semanticsLabel,
  });

  final List<double> values;
  final double height;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) return const SizedBox.shrink();
    final primary = Theme.of(context).colorScheme.primary;
    final minY = values.reduce((a, b) => a < b ? a : b);
    final maxY = values.reduce((a, b) => a > b ? a : b);
    final pad = (maxY - minY) == 0 ? 1.0 : (maxY - minY) * 0.15;
    final spots = [
      for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i]),
    ];
    return Semantics(
      label: semanticsLabel,
      child: SizedBox(
        height: ResponsiveUtils.responsiveSpacing(context, height),
        child: LineChart(
          LineChartData(
            minY: minY - pad,
            maxY: maxY + pad,
            gridData: const FlGridData(show: false),
            titlesData: const FlTitlesData(show: false),
            borderData: FlBorderData(show: false),
            lineTouchData: const LineTouchData(enabled: false),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                color: primary.withValues(alpha: 0.55),
                barWidth: 2,
                dotData: FlDotData(
                  getDotPainter: (spot, _, __, index) {
                    final last = index == spots.length - 1;
                    return FlDotCirclePainter(
                      radius: last ? 4 : 2,
                      color: last
                          ? AppColors.handActiveStart
                          : primary.withValues(alpha: 0.55),
                      strokeWidth: last ? 2 : 0,
                      strokeColor: primary,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small bars, the last one in gold. For "this week vs earlier weeks".
class InsightMiniBars extends StatelessWidget {
  const InsightMiniBars({
    super.key,
    required this.values,
    this.height = AppSpacing.xxxl,
    this.barWidth = AppSpacing.md,
    this.semanticsLabel,
  });

  final List<double> values;
  final double height;
  final double barWidth;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox.shrink();
    final primary = Theme.of(context).colorScheme.primary;
    final maxY = values.reduce((a, b) => a > b ? a : b);
    return Semantics(
      label: semanticsLabel,
      child: SizedBox(
        height: ResponsiveUtils.responsiveSpacing(context, height),
        width: values.length * (barWidth + AppSpacing.xs),
        child: BarChart(
          BarChartData(
            maxY: maxY == 0 ? 1 : maxY,
            minY: 0,
            alignment: BarChartAlignment.spaceBetween,
            gridData: const FlGridData(show: false),
            titlesData: const FlTitlesData(show: false),
            borderData: FlBorderData(show: false),
            barTouchData: BarTouchData(enabled: false),
            barGroups: [
              for (var i = 0; i < values.length; i++)
                BarChartGroupData(x: i, barRods: [
                  BarChartRodData(
                    toY: values[i],
                    width: barWidth,
                    borderRadius: BorderRadius.circular(AppSpacing.xs),
                    color: i == values.length - 1
                        ? AppColors.insightAccent
                        : primary.withValues(alpha: 0.5),
                  ),
                ]),
            ],
          ),
        ),
      ),
    );
  }
}
