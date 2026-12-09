import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/border_radius.dart';
import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/opacity.dart';

/// Which glass look a [GlassCard] uses.
enum GlassCardStyle {
  /// Strong blur, faint white fill and a hairline white edge: list cards,
  /// profile and session cards.
  frosted,

  /// Light blur behind a dark tint: panels of controls and readouts
  /// (device settings, calibration, training status).
  tinted,
}

/// A frosted-glass card on the app background.
///
/// The only place glass cards get their blur, fill, edge and radius; never
/// build a `BackdropFilter` card by hand. Dialogs and picker sheets use
/// `GlassPanel` instead.
class GlassCard extends StatelessWidget {
  const GlassCard({
    required this.child,
    this.style = GlassCardStyle.frosted,
    this.padding,
    this.borderRadius = AppBorderRadius.lg,
    this.borderColor,
    this.onTap,
    this.width,
    this.height,
    super.key,
  });

  final Widget child;
  final GlassCardStyle style;

  /// Padding inside the card; none when null.
  final EdgeInsetsGeometry? padding;

  /// Corner radius, a step of [AppBorderRadius].
  final double borderRadius;

  /// Replaces the default edge colour, e.g. to mark a selected card.
  final Color? borderColor;

  /// Makes the whole card tappable, with an ink ripple clipped to it.
  final VoidCallback? onTap;

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(borderRadius);
    final (blur, fill, edge) = switch (style) {
      GlassCardStyle.frosted => (
          AppBlur.glass,
          colorScheme.primary.withValues(alpha: AppOpacity.x10),
          colorScheme.primary.withValues(alpha: AppOpacity.x10),
        ),
      GlassCardStyle.tinted => (
          AppBlur.tint,
          AppColors.glassOverlay,
          null,
        ),
    };
    final side = borderColor ?? edge;

    Widget content =
        padding == null ? child : Padding(padding: padding!, child: child);
    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(onTap: onTap, borderRadius: radius, child: content),
      );
    }

    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: radius,
              border: side == null
                  ? null
                  : Border.all(color: side, width: AppBorderWidth.glass),
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
