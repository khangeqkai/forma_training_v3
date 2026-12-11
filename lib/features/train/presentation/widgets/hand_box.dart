import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_theme.dart';

/// The box of one hand on a live training screen. Its position says which
/// hand it is (left box = left hand), so it carries no letter: the active
/// hand is solid gold, the other glass.
///
/// Workouts show rep progress in it, max pull and Playground each hand's
/// best pull.
class HandBoxFrame extends StatelessWidget {
  final bool isActive;
  final double width;
  final double height;
  final Widget? child;

  const HandBoxFrame({
    super.key,
    required this.isActive,
    required this.width,
    required this.height,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final onBox = Theme.of(context).colorScheme.onSurface;
    return AnimatedContainer(
      duration: AppDurations.medium,
      curve: Curves.easeInOut,
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: AppBorderRadii.lg,
        gradient: isActive
            ? const LinearGradient(
                // 160 degrees: mostly downward, leaning slightly left.
                begin: Alignment(-0.34, -0.94),
                end: Alignment(0.34, 0.94),
                colors: [AppColors.gold700, AppColors.gold800],
              )
            : null,
        color: isActive
            ? null
            : onBox.withValues(alpha: AppOpacity.handInactiveFill),
        border: isActive
            ? null
            : Border.all(
                width: AppBorderWidth.hairline,
                color: onBox.withValues(alpha: AppOpacity.handInactiveBorder),
              ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: AppColors.gold700
                      .withValues(alpha: AppOpacity.handShadow),
                  blurRadius: AppShadow.glowBlur,
                  offset: AppShadow.glowOffset,
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}

/// The arrow under the active hand's box, pointing at the readout. Lines up
/// with a row of two hand boxes with an 8 px gap.
class HandArrowRow extends StatelessWidget {
  final bool left;
  final bool right;
  final double size;

  const HandArrowRow({
    super.key,
    required this.left,
    required this.right,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    Widget slot(bool shown, String key) => Expanded(
          child: Center(
            child: AnimatedSwitcher(
              duration: AppDurations.medium,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: shown
                  ? SvgPicture.asset(
                      'assets/Icons/Polygon_3.svg',
                      key: ValueKey(key),
                      width: size,
                      height: size,
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        );

    return Row(
      children: [
        slot(left, 'left_arrow'),
        const SizedBox(width: AppSpacing.sm),
        slot(right, 'right_arrow'),
      ],
    );
  }
}
