import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'glass_card.dart';
import 'motion/arrival.dart';
import 'motion/chart_reveal.dart';
import 'motion/count_up.dart';
import 'motion/press_scale.dart';

/// Shared building blocks for the training insight cards (session overview,
/// Home, Analytics), so they share one look: one big number, a quiet shape,
/// and hand boxes whose position is the hand (left box = left hand).

/// The one data card of Home and Analytics: the frosted [GlassCard] with a
/// `titleLarge` [title] on the left and one [trailing] slot on the right (a
/// device picker, a unit toggle, a settings button). Height follows the
/// content; never give a data card a fixed or square size. A card that opens
/// more ([onTap]) sinks a little while pressed, like every tappable card.
class InsightCard extends StatelessWidget {
  const InsightCard(
      {super.key, required this.child, this.title, this.trailing, this.onTap});

  final Widget child;
  final String? title;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      width: double.infinity,
      padding: const EdgeInsets.all(
          AppSpacing.md),
      onTap: onTap,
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
            const SizedBox(
                height:
                    AppSpacing.sm),
          ],
          child,
        ],
      ),
    );
  }
}

/// Text styles for insight cards, built from the theme text roles.
class InsightText {
  const InsightText._();

  /// The role keeps its own weight; [emphasis] stresses body text.
  static TextStyle _base(TextStyle? role, ColorScheme colors,
      {bool emphasis = false, Color? color, bool numbers = false}) {
    return (role ?? const TextStyle()).copyWith(
      fontWeight: emphasis ? AppFontWeight.emphasis : null,
      color: color ?? colors.primary,
      // Digits of equal width, so a number never shifts as it changes and
      // numbers line up down a list
      fontFeatures: numbers ? const [FontFeature.tabularFigures()] : null,
    );
  }

  /// Card title.
  static TextStyle title(BuildContext context) => _base(
      Theme.of(context).textTheme.titleLarge, Theme.of(context).colorScheme);

  /// Small grey label or caption.
  static TextStyle label(BuildContext context) => _base(
      Theme.of(context).textTheme.bodySmall, Theme.of(context).colorScheme,
      color: AppColors.textSecondary);

  /// Small text on a gold hand box.
  static TextStyle onGold(BuildContext context) => _base(
      Theme.of(context).textTheme.bodySmall, Theme.of(context).colorScheme);

  /// Body sentence.
  static TextStyle body(BuildContext context) => _base(
      Theme.of(context).textTheme.bodyMedium, Theme.of(context).colorScheme);

  /// Small accent text (gold).
  static TextStyle accent(BuildContext context) => _base(
      Theme.of(context).textTheme.bodySmall, Theme.of(context).colorScheme,
      emphasis: true, color: AppColors.gold300);

  /// The one big number of a card.
  static TextStyle hero(BuildContext context) => _base(
      Theme.of(context).textTheme.displayMedium, Theme.of(context).colorScheme,
      numbers: true);

  /// A number inside a hand box or row.
  static TextStyle value(BuildContext context) => _base(
      Theme.of(context).textTheme.headlineMedium,
      Theme.of(context).colorScheme,
      numbers: true);

  /// The lead number at the right of a list row ([LeadValue]).
  static TextStyle lead(BuildContext context) => _base(
      Theme.of(context).textTheme.titleLarge, Theme.of(context).colorScheme,
      numbers: true);

  /// A number in running text or a small row (counts, times).
  static TextStyle number(BuildContext context) => _base(
      Theme.of(context).textTheme.bodyMedium, Theme.of(context).colorScheme,
      emphasis: true,
      numbers: true);

  /// A quiet number under a lead value (a time, a target).
  static TextStyle quietNumber(BuildContext context) => _base(
      Theme.of(context).textTheme.bodySmall, Theme.of(context).colorScheme,
      color: AppColors.textSecondary,
      numbers: true);

  /// Unit after a number.
  static TextStyle unit(BuildContext context) => _base(
      Theme.of(context).textTheme.bodyMedium, Theme.of(context).colorScheme,
      color: AppColors.textSecondary);
}

/// A number with its unit, e.g. "34.1 kg". It counts up as its page comes
/// alive ([CountUp]); a value that is a name rather than an amount (a
/// weekday, "2nd pull") sets [countUp] false.
class InsightValue extends StatelessWidget {
  const InsightValue({
    super.key,
    required this.value,
    this.unit,
    this.hero = false,
    this.countUp = true,
  });

  final String value;
  final String? unit;
  final bool hero;
  final bool countUp;

  @override
  Widget build(BuildContext context) {
    final style = hero ? InsightText.hero(context) : InsightText.value(context);
    return CountUp(
      text: value,
      enabled: countUp,
      builder: (context, shown) => Text.rich(
        TextSpan(children: [
          TextSpan(text: shown, style: style),
          if (unit != null)
            TextSpan(text: ' $unit', style: InsightText.unit(context)),
        ]),
        semanticsLabel: unit == null ? value : '$value $unit',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// Two boxes side by side: the left box is the left hand, the right box the
/// right hand. [emphasiseLeft] / [emphasiseRight] fill a box in gold to draw
/// the eye to it; a box that turns gold while shown fades to it, and with
/// [glow] it also casts the gold glow of the live hand boxes (a record).
/// Tappable boxes sink a little while pressed.
class InsightHandBoxes extends StatelessWidget {
  const InsightHandBoxes({
    super.key,
    required this.left,
    required this.right,
    this.emphasiseLeft = false,
    this.emphasiseRight = false,
    this.glow = false,
    this.onTapLeft,
    this.onTapRight,
    this.leftLabel,
    this.rightLabel,
  });

  final List<Widget> left;
  final List<Widget> right;

  final bool emphasiseLeft;
  final bool emphasiseRight;
  final bool glow;

  /// When set, the box becomes a button (e.g. to pick a hand).
  final VoidCallback? onTapLeft;
  final VoidCallback? onTapRight;

  /// Screen-reader names for tappable boxes.
  final String? leftLabel;
  final String? rightLabel;

  @override
  Widget build(BuildContext context) {
    const gap = AppSpacing.sm;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
              child: _tappable(left, emphasiseLeft, onTapLeft, leftLabel)),
          const SizedBox(width: gap),
          Expanded(
              child: _tappable(right, emphasiseRight, onTapRight, rightLabel)),
        ],
      ),
    );
  }

  Widget _tappable(List<Widget> children, bool gold, VoidCallback? onTap,
      String? label) {
    if (onTap == null) return _HandBox(gold: gold, glow: glow, children: children);
    return Semantics(
      button: true,
      selected: gold,
      label: label,
      child: PressScale(
        builder: (onHighlightChanged) => Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            onHighlightChanged: onHighlightChanged,
            borderRadius: AppBorderRadii.insideCard,
            child: _HandBox(gold: gold, glow: glow, children: children),
          ),
        ),
      ),
    );
  }
}

/// One hand box: glass, or gold when emphasised.
class _HandBox extends StatelessWidget {
  const _HandBox(
      {required this.gold, required this.glow, required this.children});

  final bool gold;
  final bool glow;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return AnimatedContainer(
      duration: motionReduced(context) ? Duration.zero : AppDurations.medium,
      curve: Curves.easeOut,
      padding: const EdgeInsets.all(
          AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gold
              ? const [AppColors.gold700, AppColors.gold800]
              : [
                  primary.withValues(alpha: AppOpacity.x10),
                  primary.withValues(alpha: AppOpacity.x10),
                ],
        ),
        borderRadius: AppBorderRadii.insideCard,
        // Only a glowing box draws a shadow; it grows in from none
        boxShadow: gold && glow
            ? [
                BoxShadow(
                  color: AppColors.gold700.withValues(alpha: AppOpacity.x50),
                  blurRadius: AppShadow.glowBlur,
                  offset: AppShadow.glowOffset,
                ),
              ]
            : const [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

/// A quiet line of values over time; the last point is drawn in gold. It
/// draws in left to right as its page comes alive ([ChartReveal]).
class InsightSparkline extends StatelessWidget {
  const InsightSparkline({
    super.key,
    required this.values,
    this.height = AppComponentSizes.miniChart,
    this.semanticsLabel,
  });

  /// Dot radii: the latest value stands out.
  static const double _dotRadius = 2;
  static const double _lastDotRadius = 4;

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
        height: height,
        child: ChartReveal(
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
                color: primary.withValues(alpha: AppOpacity.x50),
                barWidth: 2,
                dotData: FlDotData(
                  getDotPainter: (spot, _, __, index) {
                    final last = index == spots.length - 1;
                    return FlDotCirclePainter(
                      radius: last ? _lastDotRadius : _dotRadius,
                      color: last
                          ? AppColors.gold600
                          : primary.withValues(alpha: AppOpacity.x50),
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
      ),
    );
  }
}

/// Small bars, the last one in gold. For "this week vs earlier weeks". They
/// rise from the baseline as their page comes alive ([ChartReveal]).
class InsightMiniBars extends StatelessWidget {
  const InsightMiniBars({
    super.key,
    required this.values,
    this.height = AppComponentSizes.miniChart,
    this.barWidth = defaultBarWidth,
    this.semanticsLabel,
  });

  /// Width of a bar unless the caller picks one (16).
  static const double defaultBarWidth = 16;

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
        height: height,
        width: values.length * (barWidth + AppSpacing.xs),
        child: ChartReveal(
          axis: Axis.vertical,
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
                    borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                    color: i == values.length - 1
                        ? AppColors.gold300
                        : primary.withValues(alpha: AppOpacity.x50),
                  ),
                ]),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
