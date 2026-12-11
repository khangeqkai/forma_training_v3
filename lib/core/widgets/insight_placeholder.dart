import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'insight_widgets.dart';
import 'motion/arrival.dart';

/// What a loading card shows in place of its content: faint shapes where its
/// numbers, boxes and chart will be, with a slow shimmer passing over them.
/// The shapes take the content's own text roles and sizes, so the card keeps
/// its height when the content arrives ([ContentSwap] fades it in).
///
/// A card or page that loads data shows one of these, never a spinner.
/// Spinners stay for actions under way (saving, connecting).
class InsightPlaceholder extends StatelessWidget {
  /// Custom shapes, built from [PlaceholderText] and [PlaceholderBox].
  const InsightPlaceholder({super.key, required Widget this.child})
      : _shape = _Shape.custom,
        _count = 0,
        _height = 0;

  /// The one big number of a card and its label.
  const InsightPlaceholder.hero({super.key})
      : child = null,
        _shape = _Shape.hero,
        _count = 0,
        _height = 0;

  /// Two hand boxes, each with a number and its label.
  const InsightPlaceholder.handBoxes({super.key})
      : child = null,
        _shape = _Shape.handBoxes,
        _count = 0,
        _height = 0;

  /// A chart of [height].
  const InsightPlaceholder.chart(
      {super.key, double height = AppComponentSizes.miniChart})
      : child = null,
        _shape = _Shape.chart,
        _count = 0,
        _height = height;

  /// [count] list rows: a title on the left, a lead number on the right.
  const InsightPlaceholder.rows({super.key, int count = 3})
      : child = null,
        _shape = _Shape.rows,
        _count = count,
        _height = 0;

  /// A share chart: its quiet total line, then [count] `ShareBar`s (label
  /// and count over a thin bar), [AppSpacing.sm] apart.
  const InsightPlaceholder.bars({super.key, int count = 3})
      : child = null,
        _shape = _Shape.bars,
        _count = count,
        _height = 0;

  /// The custom shapes, for the unnamed constructor.
  final Widget? child;
  final _Shape _shape;
  final int _count;
  final double _height;

  @override
  Widget build(BuildContext context) {
    final shape = switch (_shape) {
      _Shape.custom => child!,
      _Shape.hero => const _HeroShape(),
      _Shape.handBoxes => const _HandBoxesShape(),
      _Shape.chart => PlaceholderBox(height: _height),
      _Shape.rows => _RowsShape(count: _count),
      _Shape.bars => _BarsShape(count: _count),
    };
    return ExcludeSemantics(child: _Shimmer(child: shape));
  }
}

enum _Shape { custom, hero, handBoxes, chart, rows, bars }

/// A placeholder line of text in [style]: as tall as the style's line, a
/// rounded bar the height of its letters. [width] defaults to the whole
/// line.
class PlaceholderText extends StatelessWidget {
  const PlaceholderText(this.style, {super.key, this.width});

  final TextStyle style;
  final double? width;

  /// Share of a line the bar fills: about the height of capital letters.
  static const double _letterShare = 0.75;

  @override
  Widget build(BuildContext context) {
    final fontSize = style.fontSize ?? AppIconSizes.md;
    final lineHeight = fontSize * (style.height ?? 1);
    return SizedBox(
      width: width,
      height: lineHeight,
      child: Center(
        child: PlaceholderBox(
          width: width,
          height: fontSize * _letterShare,
          radius: AppBorderRadii.xs,
        ),
      ),
    );
  }
}

/// A placeholder block: a box, a chart area or a bar.
class PlaceholderBox extends StatelessWidget {
  const PlaceholderBox({
    super.key,
    this.width,
    required this.height,
    this.radius = AppBorderRadii.insideCard,
  });

  final double? width;
  final double height;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    assert(context.findAncestorWidgetOfExactType<_Shimmer>() != null,
        'PlaceholderBox is drawn inside an InsightPlaceholder');
    // Painted solid: the shimmer above gives it its faint colour
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: radius,
      ),
    );
  }
}

/// A card's content arriving in place of its placeholder (or an error in
/// place of either): the old fades out, the new fades in and the card's
/// height follows. A new value of the same content changes in place.
class ContentSwap extends StatelessWidget {
  const ContentSwap({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration =
        motionReduced(context) ? Duration.zero : AppDurations.medium;
    return AnimatedSize(
      duration: duration,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: duration,
        // Passes the card's own constraints on, so content that fills the
        // width or height still does
        // The new content alone sets the size, so the height follows it
        // while the old fades out on top
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topLeft,
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            for (final old in previous)
              Positioned(left: 0, right: 0, top: 0, child: old),
            if (current != null) current,
          ],
        ),
        child: child,
      ),
    );
  }
}

/// The faint colour of the shapes, with a brighter band sweeping across
/// them left to right.
class _Shimmer extends StatefulWidget {
  const _Shimmer({required this.child});

  final Widget child;

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: AppDurations.shimmer);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (motionReduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final base = primary.withValues(alpha: AppOpacity.x10);
    final band = primary.withValues(alpha: AppOpacity.x20);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // The band's middle runs from off the left edge to off the right
        final middle = _controller.value * 3 - 1.5;
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => LinearGradient(
            colors: [base, band, base],
            stops: const [0.35, 0.5, 0.65],
            begin: Alignment(middle - 1, 0),
            end: Alignment(middle + 1, 0),
          ).createShader(bounds),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _HeroShape extends StatelessWidget {
  const _HeroShape();

  /// Widths of the number and its label.
  static const double _numberWidth = 160;
  static const double _labelWidth = 176;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        PlaceholderText(InsightText.hero(context), width: _numberWidth),
        PlaceholderText(InsightText.label(context), width: _labelWidth),
      ],
    );
  }
}

class _HandBoxesShape extends StatelessWidget {
  const _HandBoxesShape();

  /// Widths of a box's number and its label.
  static const double _numberWidth = 96;
  static const double _labelWidth = 48;

  @override
  Widget build(BuildContext context) {
    List<Widget> box() => [
          PlaceholderText(InsightText.value(context), width: _numberWidth),
          PlaceholderText(InsightText.label(context), width: _labelWidth),
        ];
    return InsightHandBoxes(left: box(), right: box());
  }
}

class _BarsShape extends StatelessWidget {
  const _BarsShape({required this.count});

  final int count;

  /// Widths of the total line and of a bar's label.
  static const double _totalWidth = 96;
  static const double _labelWidth = 120;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        PlaceholderText(InsightText.quietNumber(context), width: _totalWidth),
        for (var i = 0; i < count; i++) ...[
          const SizedBox(height: AppSpacing.sm),
          // A ShareBar's line is as tall as its count's text
          PlaceholderText(InsightText.number(context), width: _labelWidth),
          const SizedBox(height: AppSpacing.xs),
          const PlaceholderBox(
              height: AppComponentSizes.bar, radius: AppBorderRadii.xs),
        ],
      ],
    );
  }
}

class _RowsShape extends StatelessWidget {
  const _RowsShape({required this.count});

  final int count;

  /// Widths of a row's title and its lead number.
  static const double _titleWidth = 144;
  static const double _leadWidth = 64;

  @override
  Widget build(BuildContext context) {
    final title = Theme.of(context).textTheme.titleMedium!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          Padding(
            padding: AppEdgeInsets.verticalSm,
            child: Row(
              children: [
                PlaceholderText(title, width: _titleWidth),
                const Spacer(),
                PlaceholderText(InsightText.lead(context), width: _leadWidth),
              ],
            ),
          ),
      ],
    );
  }
}
