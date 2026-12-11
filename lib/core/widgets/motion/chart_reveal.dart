import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'arrival.dart';

/// A chart growing in the first time it shows on a page that is coming
/// alive ([ArrivalRun.isLive]): a line chart draws left to right
/// ([Axis.horizontal]), a bar chart rises from its baseline
/// ([Axis.vertical]). The latest point is on the right, so it lands last.
///
/// The insight charts (`InsightSparkline`, `InsightMiniBars`,
/// `InsightColumnBars`) reveal themselves; wrap every other chart in one.
class ChartReveal extends StatefulWidget {
  const ChartReveal({
    super.key,
    required this.child,
    this.axis = Axis.horizontal,
  });

  final Widget child;
  final Axis axis;

  @override
  State<ChartReveal> createState() => _ChartRevealState();
}

class _ChartRevealState extends State<ChartReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: AppDurations.slow, value: 1);
  late final Animation<double> _curve =
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
  bool _decided = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_decided) return;
    _decided = true;
    if (!motionReduced(context) && ArrivalRun.of(context).isLive) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      clipper: _RevealClipper(_curve, widget.axis),
      child: widget.child,
    );
  }
}

class _RevealClipper extends CustomClipper<Rect> {
  _RevealClipper(this.progress, this.axis) : super(reclip: progress);

  final Animation<double> progress;
  final Axis axis;

  @override
  Rect getClip(Size size) {
    final t = progress.value;
    return switch (axis) {
      Axis.horizontal => Rect.fromLTWH(0, 0, size.width * t, size.height),
      Axis.vertical => Rect.fromLTWH(
          0, size.height * (1 - t), size.width, size.height * t),
    };
  }

  @override
  bool shouldReclip(_RevealClipper oldClipper) =>
      oldClipper.progress != progress || oldClipper.axis != axis;
}
