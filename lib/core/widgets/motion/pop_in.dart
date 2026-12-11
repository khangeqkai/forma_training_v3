import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'arrival.dart';

/// A small thing that marks a moment (a "New best" tag) popping in: it grows
/// from [_from] past full size and settles, fading in as it grows. Plays each
/// time it is first built; with reduce motion it just appears.
class PopIn extends StatefulWidget {
  const PopIn({
    super.key,
    required this.child,
    this.alignment = Alignment.centerLeft,
  });

  /// The size it starts from, and how far past full size it grows.
  static const double _from = 0.6;
  static const double _overshoot = 1.12;

  /// The point it grows from.
  final Alignment alignment;
  final Widget child;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: AppDurations.medium, value: 1);
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
        tween: Tween(begin: PopIn._from, end: PopIn._overshoot)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 2),
    TweenSequenceItem(
        tween: Tween(begin: PopIn._overshoot, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 1),
  ]).animate(_controller);
  late final Animation<double> _fade = CurvedAnimation(
      parent: _controller, curve: const Interval(0, 0.5));
  bool _decided = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_decided) return;
    _decided = true;
    if (!motionReduced(context)) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: _scale,
        alignment: widget.alignment,
        child: widget.child,
      ),
    );
  }
}
