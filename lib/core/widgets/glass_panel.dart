import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:gradient_borders/gradient_borders.dart';

import '../theme/border_radius.dart';
import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/opacity.dart';

/// Which frosted-glass look a [GlassPanel] uses.
enum GlassPanelStyle {
  /// Centered dialogs: brand gradient with a soft gradient border.
  dialog,

  /// Picker sheets: light surface tint with a full-strength gradient border.
  sheet,
}

/// The frosted-glass panel behind every dialog and picker sheet.
///
/// Radius, blur, gradients and border live here only, so dialogs cannot drift
/// apart. Wrap a centered dialog in [GlassDialog]; use the panel directly for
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
    final borderColors = switch (style) {
      GlassPanelStyle.dialog => [
          colorScheme.primary.withValues(alpha: AppOpacity.x50),
          AppColors.accent.withValues(alpha: AppOpacity.x50),
        ],
      GlassPanelStyle.sheet => [
          colorScheme.primary,
          AppColors.accent,
        ],
    };

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: AppBlur.glass, sigmaY: AppBlur.glass),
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
            border: GradientBoxBorder(
              gradient: LinearGradient(
                colors: borderColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              width: AppBorderWidth.thick,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A centered dialog on a [GlassPanel], with the backdrop blurred behind it.
///
/// Return it from a `showDialog` builder. [child] is the dialog content,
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
    return BackdropFilter(
      filter: ImageFilter.blur(
        sigmaX: AppBlur.backdrop,
        sigmaY: AppBlur.backdrop,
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
