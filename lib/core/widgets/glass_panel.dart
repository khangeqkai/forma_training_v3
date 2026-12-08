import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:gradient_borders/gradient_borders.dart';

import '../theme/border_radius.dart';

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
  static const double radius = AppBorderRadius.card;

  static const double _blurSigma = 17.5;
  static const double _borderWidth = 2;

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
          colorScheme.primaryContainer.withValues(alpha: 0.9),
          colorScheme.secondary.withValues(alpha: 0.9),
        ],
      GlassPanelStyle.sheet => [
          colorScheme.surface.withValues(alpha: 0.5),
          colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        ],
    };
    final borderColors = switch (style) {
      GlassPanelStyle.dialog => [
          colorScheme.primary.withValues(alpha: 0.5),
          colorScheme.secondaryContainer.withValues(alpha: 0.5),
        ],
      GlassPanelStyle.sheet => [
          colorScheme.primary,
          colorScheme.secondaryContainer,
        ],
    };

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: _blurSigma, sigmaY: _blurSigma),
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
              width: _borderWidth,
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

  static const double _backdropBlurSigma = 10;

  final Widget child;
  final double maxWidth;
  final double minHeight;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(
        sigmaX: _backdropBlurSigma,
        sigmaY: _backdropBlurSigma,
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
