import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Round icon button for a page header. It matches the connection pill next
/// to it: same height and the same see-through fill and outline.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;

  /// Read by screen readers and shown as the tooltip.
  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const size = AppComponentHeights.buttonMedium;
    final enabled = onPressed != null;
    final foreground = enabled
        ? colorScheme.primary
        : colorScheme.primary.withValues(alpha: AppOpacity.x50);

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: SizedBox(
          width: size,
          height: size,
          child: Material(
            color: colorScheme.primary.withValues(alpha: AppOpacity.x10),
            shape: CircleBorder(
              side: BorderSide(
                color: colorScheme.primary.withValues(alpha: AppOpacity.x50),
              ),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: enabled
                  ? () {
                      HapticFeedback.selectionClick();
                      onPressed!();
                    }
                  : null,
              child: Icon(
                icon,
                size: ResponsiveUtils.responsiveIconSize(
                    context, AppIconSizes.md),
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
