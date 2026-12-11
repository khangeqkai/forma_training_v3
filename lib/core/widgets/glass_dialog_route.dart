import 'package:flutter/material.dart';

import '../theme/durations.dart';
import '../theme/opacity.dart';

/// Opens a dialog with the app's pop-up motion. Use it in place of
/// `showDialog` (the design token guard rejects that one).
///
/// The dialog fades in while growing from 92% to full size, the same
/// entrance the main tabs use (`TabFadeThrough`), and fades out quickly when
/// it closes. With the system's reduce motion setting on, it opens and closes
/// instantly.
Future<T?> showGlassDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color? barrierColor,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  return navigator.push<T>(
    GlassDialogRoute<T>(
      context: context,
      builder: builder,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      barrierDismissible: barrierDismissible,
      barrierColor: barrierColor ??
          Theme.of(context).colorScheme.scrim.withValues(alpha: AppOpacity.x50),
      reduceMotion: MediaQuery.disableAnimationsOf(context),
    ),
  );
}

/// A Material dialog route with the app's pop-up motion (see
/// [showGlassDialog]).
class GlassDialogRoute<T> extends DialogRoute<T> {
  GlassDialogRoute({
    required super.context,
    required super.builder,
    super.themes,
    super.barrierColor,
    super.barrierDismissible,
    required this.reduceMotion,
  }) : super(traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop);

  /// The system's reduce motion setting when the dialog opened.
  final bool reduceMotion;

  @override
  Duration get transitionDuration =>
      reduceMotion ? Duration.zero : AppDurations.medium;

  @override
  Duration get reverseTransitionDuration =>
      reduceMotion ? Duration.zero : AppDurations.fast;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      _PopUpTransition(animation: animation, child: child);
}

/// How far the pop-up around this widget has faded in, from 0 to 1.
///
/// A backdrop blur inside a fading layer has nothing behind it to blur, so
/// the pop-up transition does not fade its dialog as one layer. It passes the
/// fade down instead, and the glass surfaces (`GlassDialog`, `GlassPanel`)
/// ramp their blur with it and fade only what they draw over the blur.
/// Outside a pop-up the fade is 1: fully shown.
class PopUpFade extends InheritedWidget {
  const PopUpFade({required this.opacity, required super.child, super.key});

  final double opacity;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PopUpFade>()?.opacity ?? 1;

  @override
  bool updateShouldNotify(PopUpFade oldWidget) => oldWidget.opacity != opacity;
}

/// Opening: fade in and grow from [_startScale]. Closing: fade out at full
/// size, so the dialog does not shrink back on its way out. The fade is
/// applied by the dialog's glass ([PopUpFade]).
class _PopUpTransition extends AnimatedWidget {
  /// Size the dialog grows from, as the tabs do.
  static const double _startScale = 0.92;

  const _PopUpTransition({
    required Animation<double> animation,
    required this.child,
  }) : super(listenable: animation);

  final Widget child;

  Animation<double> get _animation => listenable as Animation<double>;

  @override
  Widget build(BuildContext context) {
    final t = _animation.value;
    final closing = _animation.status == AnimationStatus.reverse;
    // A closing route's animation runs from 1 back to 0: flipping the
    // accelerate curve makes the fade start slowly and finish fast.
    final opacity = closing
        ? Easing.emphasizedAccelerate.flipped.transform(t)
        : Easing.emphasizedDecelerate.transform(t);
    final scale = closing ? 1.0 : _startScale + (1 - _startScale) * opacity;
    return PopUpFade(
      opacity: opacity,
      child: Transform.scale(scale: scale, child: child),
    );
  }
}
