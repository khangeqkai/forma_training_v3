import 'package:flutter/material.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/component_heights.dart';

/// One display-only box of the verification code.
///
/// The boxes never take input themselves: a single text field laid over the
/// whole row owns the keyboard (see [OtpInputWidget]). Six separate inputs
/// that pass focus to each other do not work in iOS browsers, where the
/// keyboard only opens for a focus that comes straight from the user's tap.
class OtpDigitBox extends StatelessWidget {
  const OtpDigitBox({
    super.key,
    required this.digit,
    required this.isActive,
    required this.isLoading,
  });

  /// The digit shown in this box, or an empty string.
  final String digit;

  /// Whether the next typed digit lands in this box.
  final bool isActive;

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasValue = digit.isNotEmpty;

    final Color borderColor;
    final double borderWidth;
    if (isLoading) {
      borderColor = colorScheme.primary.withValues(alpha: 0.2);
      borderWidth = 1;
    } else if (isActive || hasValue) {
      borderColor = colorScheme.primary;
      borderWidth = 2;
    } else {
      borderColor = colorScheme.primary.withValues(alpha: 0.3);
      borderWidth = 1;
    }

    final double fillAlpha;
    if (isLoading) {
      fillAlpha = 0.3;
    } else if (isActive || hasValue) {
      fillAlpha = 0.4;
    } else {
      fillAlpha = 0.25;
    }

    return Expanded(
      child: Container(
        height: AppComponentHeights.inputFieldLarge,
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colorScheme.tertiary.withValues(alpha: fillAlpha),
          borderRadius: AppBorderRadii.medium,
          border: Border.all(color: borderColor, width: borderWidth),
        ),
        child: Text(
          digit,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: isLoading
                    ? colorScheme.primary.withValues(alpha: 0.5)
                    : colorScheme.primary,
              ),
        ),
      ),
    );
  }
}
