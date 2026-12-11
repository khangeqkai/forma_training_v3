import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'glass_card.dart';

/// The tinted, rounded box behind every form field.
///
/// Tap-to-pick fields (grade, weight, device, rating...) put their content in
/// it directly; the box is always [AppComponentHeights.inputField] tall with
/// the content centered vertically, so every field lines up whatever it
/// holds. Text inputs use it as their background and pad their text with
/// [AppEdgeInsets.formField], which gives the same height.
///
/// A tap-to-pick field shows a down arrow at its end, so it never looks like
/// a text input; set [isPicker] false only for a tappable field that is not a
/// picker.
class FormFieldSurface extends StatelessWidget {
  const FormFieldSurface({
    required this.child,
    this.onTap,
    this.fixedHeight = true,
    this.isPicker,
    this.overImage = false,
    super.key,
  });

  final Widget child;

  /// Called when the field is tapped; null for fields with their own controls.
  final VoidCallback? onTap;

  /// False for multi-line text inputs that grow with their content.
  final bool fixedHeight;

  /// Shows the picker arrow. Defaults to true when [onTap] is set.
  final bool? isPicker;

  /// The field sits over a photo (sign-in): its box is tinted glass, since
  /// the plain fill is made for the dark gradient and vanishes on a photo.
  final bool overImage;

  @override
  Widget build(BuildContext context) {
    final picker = isPicker ?? onTap != null;
    final content = !picker
        ? child
        : Row(
            children: [
              Expanded(child: child),
              Icon(
                Icons.expand_more,
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: AppOpacity.x60),
                size: ResponsiveUtils.responsiveIconSize(
                    context, AppIconSizes.md),
              ),
            ],
          );
    if (overImage) {
      return GlassCard(
        style: GlassCardStyle.tinted,
        width: double.infinity,
        height: fixedHeight ? AppComponentHeights.inputField : null,
        borderRadius: AppBorderRadius.md,
        padding: fixedHeight ? AppEdgeInsets.formFieldHorizontal : null,
        onTap: onTap,
        child: fixedHeight
            ? Align(alignment: Alignment.centerLeft, child: content)
            : content,
      );
    }
    final surface = Container(
      width: double.infinity,
      height: fixedHeight ? AppComponentHeights.inputField : null,
      padding: fixedHeight ? AppEdgeInsets.formFieldHorizontal : null,
      alignment: fixedHeight ? Alignment.centerLeft : null,
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surface
            .withValues(alpha: AppOpacity.x10),
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
      ),
      child: content,
    );

    if (onTap == null) return surface;
    return GestureDetector(onTap: onTap, child: surface);
  }
}

/// A form field with its name above it, so a filled field still says what it
/// holds. Every form puts a caption on every field this way.
class LabelledField extends StatelessWidget {
  const LabelledField({required this.label, required this.child, super.key});

  final String label;

  /// The field itself: a [FormFieldSurface] or a text input built on one.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: AppOpacity.x80),
              ),
        ),
        AppSizedBox.heightSm,
        child,
      ],
    );
  }
}
