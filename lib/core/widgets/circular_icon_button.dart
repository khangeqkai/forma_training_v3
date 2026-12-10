import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class CircularIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? iconColor;
  final Color? backgroundColor;
  final double? size;
  final bool isSelected;
  final bool enableHapticFeedback;
  final double? iconSize;

  const CircularIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.iconColor,
    this.backgroundColor,
    this.size,
    this.isSelected = false,
    this.enableHapticFeedback = true,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final buttonSize = size ?? BottomBarGeometry.of(context).buttonSize;
    final effectiveIconSize = iconSize ?? 24.0;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      width: buttonSize,
      height: buttonSize,
      decoration: BoxDecoration(
        color: backgroundColor ?? colorScheme.surface,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: AppOpacity.x10),
            blurRadius: 8,
            offset: const Offset(0, BottomBarGeometry.buttonShadowOffsetY),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed != null
              ? () {
                  if (enableHapticFeedback) {
                    HapticFeedback.selectionClick();
                  }
                  onPressed!();
                }
              : null,
          borderRadius: BorderRadius.circular(buttonSize / 2), // Dynamic radius based on size
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: isSelected
                  ? colorScheme.onSurface.withValues(alpha: AppOpacity.x20)
                  : Colors.transparent,
              // Gold (tertiary) marks the active state everywhere.
              border: isSelected
                  ? Border.all(
                      color: colorScheme.tertiary,
                      width: AppBorderWidth.hairline,
                    )
                  : null,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  icon,
                  key: ValueKey(isSelected),
                  size: effectiveIconSize,
                  color: iconColor ?? colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}