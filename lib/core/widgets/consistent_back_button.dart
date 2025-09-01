import 'package:flutter/material.dart';
import 'circular_icon_button.dart';

class ConsistentBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? iconColor;
  final Color? backgroundColor;
  final double? size;
  final IconData icon;

  const ConsistentBackButton({
    super.key,
    this.onPressed,
    this.iconColor,
    this.backgroundColor,
    this.size,
    this.icon = Icons.arrow_back,
  });

  @override
  Widget build(BuildContext context) {
    return CircularIconButton(
      icon: icon,
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
      iconColor: iconColor,
      backgroundColor: backgroundColor,
      size: size,
      isSelected: false,
      enableHapticFeedback: true,
    );
  }
}

// Positioned variant for absolute positioning scenarios
class PositionedBackButton extends StatelessWidget {
  final double? left;
  final double? top;
  final double? right;
  final double? bottom;
  final VoidCallback? onPressed;
  final Color? iconColor;
  final Color? backgroundColor;
  final double? size;
  final IconData icon;

  const PositionedBackButton({
    super.key,
    this.left,
    this.top,
    this.right,
    this.bottom,
    this.onPressed,
    this.iconColor,
    this.backgroundColor,
    this.size,
    this.icon = Icons.arrow_back,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final sideSpacing = isSmallScreen ? 8.0 : 16.0;

    return Positioned(
      left: left ?? sideSpacing,
      top: top,
      right: right,
      bottom: bottom,
      child: ConsistentBackButton(
        onPressed: onPressed,
        iconColor: iconColor,
        backgroundColor: backgroundColor,
        size: size,
        icon: icon,
      ),
    );
  }
}

// Standardized back button that matches bottom navigation bar positioning exactly
// Place this inside a Stack widget to position it like the bottom nav Add button
class StandardizedBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? iconColor;
  final Color? backgroundColor;
  final IconData icon;

  const StandardizedBackButton({
    super.key,
    this.onPressed,
    this.iconColor,
    this.backgroundColor,
    this.icon = Icons.arrow_back,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final sideSpacing = isSmallScreen ? 8.0 : 16.0;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final leftPadding = MediaQuery.of(context).viewPadding.left;
    final isDisabled = onPressed == null;

    // Match bottom navigation exact positioning with horizontal safe area
    // This creates a positioned widget at the bottom left, matching the nav bar Add button
    return Positioned(
      left: leftPadding + sideSpacing,
      bottom: bottomPadding +
          8.0 +
          (isSmallScreen
              ? 15.0
              : 15.0), // AppSpacing.sm + vertical center offset
      child: Opacity(
        opacity: isDisabled ? 0.5 : 1.0, // Blur effect when disabled
        child: CircularIconButton(
          icon: icon,
          onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
          iconColor: iconColor ?? Theme.of(context).colorScheme.onSurface,
          backgroundColor:
              backgroundColor ?? Theme.of(context).colorScheme.surface,
          isSelected: false,
          enableHapticFeedback: !isDisabled,
        ),
      ),
    );
  }
}

// Skip rep button that mirrors StandardizedBackButton positioning on the right side
// Place this inside a Stack widget for endurance training skip functionality
class StandardizedSkipRepButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? iconColor;
  final Color? backgroundColor;

  const StandardizedSkipRepButton({
    super.key,
    this.onPressed,
    this.iconColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final sideSpacing = isSmallScreen ? 8.0 : 16.0;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final rightPadding = MediaQuery.of(context).viewPadding.right;
    final isDisabled = onPressed == null;

    // Mirror the StandardizedBackButton positioning on the right side with horizontal safe area
    return Positioned(
      right: rightPadding + sideSpacing,
      bottom: bottomPadding +
          8.0 +
          (isSmallScreen
              ? 15.0
              : 15.0), // AppSpacing.sm + vertical center offset
      child: Opacity(
        opacity: isDisabled ? 0.5 : 1.0, // Visual feedback for disabled state
        child: CircularIconButton(
          icon: Icons.skip_next,
          onPressed: onPressed,
          iconColor: iconColor ?? Theme.of(context).colorScheme.onSurface,
          backgroundColor:
              backgroundColor ?? Theme.of(context).colorScheme.surface,
          isSelected: false,
          enableHapticFeedback: !isDisabled,
        ),
      ),
    );
  }
}
