import 'package:flutter/material.dart';

/// A tappable area that is not a Material button or an `InkWell`.
///
/// With a mouse (the browser on a laptop) it shows the hand pointer while
/// [onTap] is set, as buttons and `InkWell` do by themselves. Every custom tap
/// target uses it in place of a bare `GestureDetector`, so nothing tappable
/// looks inert under the pointer.
class TapTarget extends StatelessWidget {
  const TapTarget({
    required this.onTap,
    required this.child,
    this.behavior,
    super.key,
  });

  /// Null when the target is disabled: the pointer then stays an arrow.
  final VoidCallback? onTap;

  final HitTestBehavior? behavior;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Not opaque: it only sets the cursor, so a hover-aware parent (an
    // InkWell row) still sees the mouse.
    return MouseRegion(
      opaque: false,
      cursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
      child: GestureDetector(behavior: behavior, onTap: onTap, child: child),
    );
  }
}
