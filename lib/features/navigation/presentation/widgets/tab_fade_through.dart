import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Switches the main tabs with Material's fade through: the old tab fades
/// out over the first 30% of the switch, then the new one fades in while
/// growing from 92% to full size.
///
/// The tabs are separate places rather than steps in a row, so they fade
/// instead of sliding. With the system's reduce motion setting on, the switch
/// is instant.
class TabFadeThrough extends StatelessWidget {
  /// Identifies the tab shown; a new value starts a switch.
  final Object tabKey;
  final Widget child;

  const TabFadeThrough({
    super.key,
    required this.tabKey,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppDurations.medium;

    return AnimatedSwitcher(
      duration: duration,
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: [...previous, if (current != null) current],
      ),
      transitionBuilder: _transition,
      child: KeyedSubtree(key: ValueKey(tabKey), child: child),
    );
  }

  static Widget _transition(Widget child, Animation<double> animation) =>
      _FadeThroughTransition(animation: animation, child: child);
}

/// One tab's side of the switch. Whether it is leaving is read from its
/// animation's direction each frame, not from its key: a tab tapped again
/// while it is still fading out is a new, separate entry.
///
/// Both sides keep the same widget tree, so the leaving tab keeps its state
/// while it fades.
class _FadeThroughTransition extends AnimatedWidget {
  /// Share of the switch the old tab takes to fade out, and the new one waits.
  static const double _outgoingShare = 0.3;

  /// Size the new tab grows from.
  static const double _incomingStartScale = 0.92;

  static const _fadeOut = Interval(1 - _outgoingShare, 1);
  static const _fadeIn = Interval(
    _outgoingShare,
    1,
    curve: Easing.emphasizedDecelerate,
  );

  const _FadeThroughTransition({
    required Animation<double> animation,
    required this.child,
  }) : super(listenable: animation);

  final Widget child;

  Animation<double> get _animation => listenable as Animation<double>;

  @override
  Widget build(BuildContext context) {
    final t = _animation.value;
    // A leaving tab's animation runs from 1 back to 0
    final leaving = _animation.status == AnimationStatus.reverse;
    final double opacity;
    final double scale;
    if (leaving) {
      opacity = _fadeOut.transform(t);
      scale = 1;
    } else {
      opacity = _fadeIn.transform(t);
      scale = _incomingStartScale + (1 - _incomingStartScale) * opacity;
    }
    return IgnorePointer(
      ignoring: leaving,
      child: Opacity(
        opacity: opacity,
        child: Transform.scale(scale: scale, child: child),
      ),
    );
  }
}
