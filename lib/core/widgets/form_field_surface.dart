import 'package:flutter/material.dart';

import '../theme/border_radius.dart';
import '../theme/component_heights.dart';
import '../theme/spacing.dart';

/// The tinted, rounded box behind every form field.
///
/// Tap-to-pick fields (grade, weight, device, rating...) put their content in
/// it directly; the box is always [AppComponentHeights.inputField] tall with
/// the content centered vertically, so every field lines up whatever it
/// holds. Text inputs use it as their background and pad their text with
/// [AppEdgeInsets.formField], which gives the same height.
class FormFieldSurface extends StatelessWidget {
  const FormFieldSurface({
    required this.child,
    this.onTap,
    this.fixedHeight = true,
    super.key,
  });

  final Widget child;

  /// Called when the field is tapped; null for fields with their own controls.
  final VoidCallback? onTap;

  /// False for multi-line text inputs that grow with their content.
  final bool fixedHeight;

  @override
  Widget build(BuildContext context) {
    final surface = Container(
      width: double.infinity,
      height: fixedHeight ? AppComponentHeights.inputField : null,
      padding: fixedHeight ? AppEdgeInsets.formFieldHorizontal : null,
      alignment: fixedHeight ? Alignment.centerLeft : null,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppBorderRadius.large),
      ),
      child: child,
    );

    if (onTap == null) return surface;
    return GestureDetector(onTap: onTap, child: surface);
  }
}
