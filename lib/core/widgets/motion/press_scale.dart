import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'arrival.dart';

/// A tappable surface that sinks a little while a finger is on it, so it
/// feels pressed before the next page opens.
///
/// [builder] builds the surface with its `InkWell`, handing it the
/// `onHighlightChanged` to pass on: the ink says when a press starts and
/// when it ends or turns into a scroll, and the ripple stays on the
/// surface's own `Material`. `GlassCard` uses it for every card with an
/// `onTap`, `InsightHandBoxes` for tappable hand boxes.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.builder});

  /// The size of a pressed surface.
  static const double pressedScale = 0.98;

  final Widget Function(ValueChanged<bool> onHighlightChanged) builder;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _onHighlightChanged(bool pressed) {
    if (pressed != _pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? PressScale.pressedScale : 1,
      duration: motionReduced(context) ? Duration.zero : AppDurations.fast,
      curve: Curves.easeOut,
      child: widget.builder(_onHighlightChanged),
    );
  }
}
