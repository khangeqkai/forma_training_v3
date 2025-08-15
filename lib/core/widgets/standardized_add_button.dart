import 'package:flutter/material.dart';
import 'circular_icon_button.dart';

/// Standardized add button that matches back button positioning exactly
/// Place this inside a Stack widget to position it symmetrically to the back button
class StandardizedAddButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? iconColor;
  final Color? backgroundColor;
  final IconData icon;

  const StandardizedAddButton({
    super.key,
    required this.onPressed,
    this.iconColor,
    this.backgroundColor,
    this.icon = Icons.add,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final sideSpacing = isSmallScreen ? 8.0 : 16.0;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

    // Match bottom navigation exact positioning but on the right side
    return Positioned(
      right: sideSpacing,
      bottom: bottomPadding +
          8.0 +
          (isSmallScreen
              ? 15.0
              : 15.0), // AppSpacing.sm + vertical center offset
      child: CircularIconButton(
        icon: icon,
        onPressed: onPressed,
        iconColor: iconColor ?? Theme.of(context).colorScheme.onSurface,
        backgroundColor:
            backgroundColor ?? Theme.of(context).colorScheme.surface,
        isSelected: false,
        enableHapticFeedback: true,
      ),
    );
  }
}