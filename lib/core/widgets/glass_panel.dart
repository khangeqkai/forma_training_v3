import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/border_radius.dart';
import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/opacity.dart';
import 'glass_dialog_route.dart';

/// Which frosted-glass look a [GlassPanel] uses.
enum GlassPanelStyle {
  /// Centered dialogs: brand background gradient.
  dialog,

  /// Picker sheets: light surface tint.
  sheet,
}

/// The frosted-glass panel behind every dialog and picker sheet.
///
/// Radius, blur, gradients and border live here only, so dialogs cannot drift
/// apart. The border is a neutral white hairline: pop-ups carry no brand
/// orange, so their colour never reads as a warning. A dialog's meaning is
/// shown by its icon badge (`DialogIconBadge`). Wrap a centered dialog in [GlassDialog]; use the panel directly for
/// sheets, which keep their own outer layout (height, bottom padding).
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    required this.child,
    this.style = GlassPanelStyle.dialog,
    this.constraints,
    this.height,
    super.key,
  });

  /// Corner radius shared by every glass surface.
  static const double radius = AppBorderRadius.lg;


  final Widget child;
  final GlassPanelStyle style;
  final BoxConstraints? constraints;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final borderRadius = BorderRadius.circular(radius);

    final fillColors = switch (style) {
      GlassPanelStyle.dialog => [
          AppColors.backgroundTop.withValues(alpha: AppOpacity.x90),
          AppColors.backgroundBottom.withValues(alpha: AppOpacity.x90),
        ],
      GlassPanelStyle.sheet => [
          colorScheme.surface.withValues(alpha: AppOpacity.x50),
          colorScheme.surfaceContainerHighest.withValues(alpha: AppOpacity.x50),
        ],
    };

    // In a pop-up the blur ramps in with the fade, and only what is drawn
    // over the blur fades (see PopUpFade)
    final fade = PopUpFade.of(context);
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
            sigmaX: AppBlur.glass * fade, sigmaY: AppBlur.glass * fade),
        child: Opacity(
          opacity: fade,
          child: Container(
          height: height,
          constraints: constraints,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: fillColors,
            ),
            borderRadius: borderRadius,
            border: Border.all(
              color: colorScheme.onSurface.withValues(alpha: AppOpacity.x20),
              width: AppBorderWidth.hairline,
            ),
          ),
          child: child,
          ),
        ),
      ),
    );
  }
}

/// A centered dialog on a [GlassPanel], with the backdrop blurred behind it.
///
/// Return it from a `showGlassDialog` builder. [child] is the dialog content,
/// including its own padding.
class GlassDialog extends StatelessWidget {
  const GlassDialog({
    required this.child,
    this.maxWidth = 450,
    this.minHeight = 0,
    this.maxHeight = double.infinity,
    super.key,
  });

  final Widget child;
  final double maxWidth;
  final double minHeight;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final fade = PopUpFade.of(context);
    return BackdropFilter(
      filter: ImageFilter.blur(
        sigmaX: AppBlur.backdrop * fade,
        sigmaY: AppBlur.backdrop * fade,
      ),
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: GlassPanel(
          constraints: BoxConstraints(
            maxWidth: maxWidth,
            minHeight: minHeight,
            maxHeight: maxHeight,
          ),
          child: child,
        ),
      ),
    );
  }
}
