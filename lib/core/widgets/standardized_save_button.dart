import 'package:flutter/material.dart';
import '../theme/spacing.dart';
import '../theme/border_radius.dart';

/// Standardized save button that matches the bottom navigation middle button
/// Place this inside a Stack widget to position it like the navigation's center section
class StandardizedSaveButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final IconData icon;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? textColor;
  final bool useGradient;

  const StandardizedSaveButton({
    super.key,
    required this.onPressed,
    this.text = 'Save Changes',
    this.icon = Icons.save,
    this.backgroundColor,
    this.iconColor,
    this.textColor,
    this.useGradient = true,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final colorScheme = Theme.of(context).colorScheme;
    
    // Match navigation bar dimensions
    final containerHeight = isSmallScreen ? 72.0 : 80.0;
    final buttonHeight = isSmallScreen ? AppSpacing.navButtonHeightSmall : AppSpacing.navButtonHeightStandard;
    final sideSpacing = isSmallScreen ? 8.0 : 16.0;
    final buttonWidth = isSmallScreen ? 168.0 : 184.0;
    
    return Positioned(
      left: 0,
      right: 0,
      bottom: bottomPadding + AppSpacing.sm, // Match navigation positioning
      child: Container(
        height: containerHeight,
        margin: EdgeInsets.symmetric(horizontal: sideSpacing),
        child: Center(
          child: Container(
            width: buttonWidth,
            height: buttonHeight,
            decoration: BoxDecoration(
              gradient: useGradient ? LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  backgroundColor ?? colorScheme.secondaryContainer,
                  (backgroundColor ?? colorScheme.secondaryContainer).withValues(alpha: 0.8),
                ],
              ) : null,
              color: useGradient ? null : (backgroundColor ?? colorScheme.secondaryContainer),
              borderRadius: BorderRadius.circular(AppBorderRadius.button),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onPressed,
                borderRadius: BorderRadius.circular(AppBorderRadius.button),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        color: iconColor ?? colorScheme.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        text,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: textColor ?? colorScheme.primary,
                              fontSize: isSmallScreen ? 14 : 16,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}