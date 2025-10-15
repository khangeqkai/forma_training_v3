import 'package:flutter/material.dart';
import '../theme/spacing.dart';
import '../theme/border_radius.dart';
import 'circular_icon_button.dart';

/// Unified bottom bar component that handles all bottom bar variations in the app.
/// This replaces StandardizedBackButton, StandardizedAddButton, StandardizedSaveButton,
/// StandardizedSkipRepButton, MaxPullSaveBottomActionBar, and CustomBottomNavigation
/// positioning logic with a single, consistent implementation.
class UnifiedBottomBar extends StatelessWidget {
  /// Widget to display in the left position (typically back button)
  final Widget? leftButton;

  /// Widget to display in the center position (navigation items or save button)
  final Widget? centerContent;

  /// Widget to display in the right position (add, skip, or profile button)
  final Widget? rightButton;

  /// Whether to show the floating background (for main navigation only)
  final bool showFloatingBackground;

  /// Whether this bar should be hidden when keyboard is visible
  final bool hideOnKeyboard;

  /// Optional custom height for the container (defaults to responsive height)
  final double? customHeight;

  /// Optional custom bottom padding (defaults to system padding + AppSpacing.sm)
  final double? customBottomPadding;

  const UnifiedBottomBar({
    super.key,
    this.leftButton,
    this.centerContent,
    this.rightButton,
    this.showFloatingBackground = false,
    this.hideOnKeyboard = false,
    this.customHeight,
    this.customBottomPadding,
  });

  /// Factory constructor for back button only
  factory UnifiedBottomBar.backOnly({
    VoidCallback? onPressed,
    Color? iconColor,
    Color? backgroundColor,
    IconData icon = Icons.arrow_back,
  }) {
    return UnifiedBottomBar(
      leftButton: CircularIconButton(
        icon: icon,
        onPressed: onPressed,
        iconColor: iconColor,
        backgroundColor: backgroundColor,
        isSelected: false,
        enableHapticFeedback: true,
      ),
    );
  }

  /// Factory constructor for back and save buttons
  factory UnifiedBottomBar.backAndSave({
    VoidCallback? onBack,
    required VoidCallback onSave,
    String saveText = 'Save Changes',
    IconData saveIcon = Icons.save,
    bool hideOnKeyboard = true,
  }) {
    return UnifiedBottomBar(
      leftButton: CircularIconButton(
        icon: Icons.arrow_back,
        onPressed: onBack,
        isSelected: false,
        enableHapticFeedback: true,
      ),
      centerContent: _SaveButton(
        onPressed: onSave,
        text: saveText,
        icon: saveIcon,
      ),
      hideOnKeyboard: hideOnKeyboard,
    );
  }

  /// Factory constructor for back and add buttons
  factory UnifiedBottomBar.backAndAdd({
    VoidCallback? onBack,
    required VoidCallback onAdd,
    IconData addIcon = Icons.add,
  }) {
    return UnifiedBottomBar(
      leftButton: CircularIconButton(
        icon: Icons.arrow_back,
        onPressed: onBack,
        isSelected: false,
        enableHapticFeedback: true,
      ),
      rightButton: CircularIconButton(
        icon: addIcon,
        onPressed: onAdd,
        isSelected: false,
        enableHapticFeedback: true,
      ),
    );
  }

  /// Factory constructor for back and delete buttons
  factory UnifiedBottomBar.backAndDelete({
    VoidCallback? onBack,
    required VoidCallback onDelete,
    IconData deleteIcon = Icons.delete_outline,
  }) {
    return UnifiedBottomBar(
      leftButton: CircularIconButton(
        icon: Icons.arrow_back,
        onPressed: onBack,
        isSelected: false,
        enableHapticFeedback: true,
      ),
      rightButton: CircularIconButton(
        icon: deleteIcon,
        onPressed: onDelete,
        isSelected: false,
        enableHapticFeedback: true,
      ),
    );
  }

  /// Factory constructor for back and skip buttons (training mode)
  factory UnifiedBottomBar.backAndSkip({
    VoidCallback? onBack,
    VoidCallback? onSkip,
    bool showSkip = true,
  }) {
    return UnifiedBottomBar(
      leftButton: CircularIconButton(
        icon: Icons.arrow_back,
        onPressed: onBack,
        isSelected: false,
        enableHapticFeedback: true,
      ),
      rightButton: showSkip
          ? Opacity(
              opacity: onSkip != null ? 1.0 : 0.5,
              child: CircularIconButton(
                icon: Icons.skip_next,
                onPressed: onSkip,
                isSelected: false,
                enableHapticFeedback: onSkip != null,
              ),
            )
          : null,
    );
  }

  /// Factory constructor for save/discard pattern
  factory UnifiedBottomBar.saveOrDiscard({
    required VoidCallback onSave,
    required VoidCallback onDiscard,
    String saveText = 'Save',
    String discardText = 'No',
  }) {
    return UnifiedBottomBar(
      centerContent: _SaveButton(
        onPressed: onSave,
        text: saveText,
        icon: Icons.save,
      ),
      rightButton: CircularIconButton(
        icon: Icons.close,
        onPressed: onDiscard,
        isSelected: false,
        enableHapticFeedback: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    // Keyboard visibility check
    final keyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;
    if (hideOnKeyboard && keyboardVisible) {
      return const SizedBox.shrink();
    }

    // Responsive dimensions matching navigation bar
    final containerHeight = customHeight ?? (isSmallScreen ? 72.0 : 80.0);
    final sideSpacing = isSmallScreen ? 8.0 : 16.0;
    final buttonSpacing = isSmallScreen ? AppSpacing.navigationButtonSpacing : AppSpacing.buttonSpace;
    final circularButtonSize = isSmallScreen ? AppSpacing.navButtonHeightSmall : AppSpacing.navButtonHeightStandard;

    // System padding
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final leftPadding = MediaQuery.of(context).viewPadding.left;
    final rightPadding = MediaQuery.of(context).viewPadding.right;

    // Final bottom position - consistent across ALL uses
    final bottomPosition = customBottomPadding ?? (bottomPadding + AppSpacing.sm);

    return Positioned(
      left: 0,
      right: 0,
      bottom: bottomPosition,
      child: Container(
        height: containerHeight,
        margin: EdgeInsets.only(
          left: showFloatingBackground ? sideSpacing : 0,
          right: showFloatingBackground ? sideSpacing : 0,
        ),
        child: Stack(
          children: [
            // Left button slot
            if (leftButton != null)
              Positioned(
                left: showFloatingBackground ? 0 : (leftPadding + sideSpacing),
                top: (containerHeight - circularButtonSize) / 2,
                width: circularButtonSize,
                height: circularButtonSize,
                child: leftButton!,
              ),

            // Center content slot
            if (centerContent != null)
              Positioned(
                left: buttonSpacing,
                right: buttonSpacing,
                top: (containerHeight - circularButtonSize) / 2,
                height: circularButtonSize,
                child: Center(child: centerContent!),
              ),

            // Right button slot
            if (rightButton != null)
              Positioned(
                right: showFloatingBackground ? 0 : (rightPadding + sideSpacing),
                top: (containerHeight - circularButtonSize) / 2,
                width: circularButtonSize,
                height: circularButtonSize,
                child: rightButton!,
              ),
          ],
        ),
      ),
    );
  }
}

/// Internal save button widget used by the unified bar
class _SaveButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final IconData icon;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? textColor;

  const _SaveButton({
    required this.onPressed,
    required this.text,
    required this.icon,
    this.backgroundColor,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final buttonWidth = isSmallScreen ? 168.0 : 184.0;
    final buttonHeight = isSmallScreen ? AppSpacing.navButtonHeightSmall : AppSpacing.navButtonHeightStandard;
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Ensure button doesn't exceed available space
        final maxWidth = constraints.maxWidth;
        final finalWidth = maxWidth > buttonWidth ? buttonWidth : maxWidth;

        return Container(
          width: finalWidth,
          height: buttonHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                backgroundColor ?? colorScheme.secondaryContainer,
                (backgroundColor ?? colorScheme.secondaryContainer).withValues(alpha: 0.8),
              ],
            ),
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
        );
      },
    );
  }
}

/// Extension to provide easy migration from old button widgets
extension UnifiedBottomBarExtensions on UnifiedBottomBar {
  /// Creates a StandardizedBackButton replacement
  static Widget standardizedBackButton({
    BuildContext? context,
    VoidCallback? onPressed,
    Color? iconColor,
    Color? backgroundColor,
    IconData icon = Icons.arrow_back,
  }) {
    final effectiveOnPressed = onPressed ?? (context != null ? () => Navigator.of(context).maybePop() : null);

    return UnifiedBottomBar.backOnly(
      onPressed: effectiveOnPressed,
      iconColor: iconColor,
      backgroundColor: backgroundColor,
      icon: icon,
    );
  }

  /// Creates a StandardizedAddButton replacement
  static Widget standardizedAddButton({
    required VoidCallback onPressed,
    Color? iconColor,
    Color? backgroundColor,
    IconData icon = Icons.add,
  }) {
    return UnifiedBottomBar(
      rightButton: CircularIconButton(
        icon: icon,
        onPressed: onPressed,
        iconColor: iconColor,
        backgroundColor: backgroundColor,
        isSelected: false,
        enableHapticFeedback: true,
      ),
    );
  }

  /// Creates a StandardizedSaveButton replacement
  static Widget standardizedSaveButton({
    required VoidCallback onPressed,
    String text = 'Save Changes',
    IconData icon = Icons.save,
    Color? backgroundColor,
    Color? iconColor,
    Color? textColor,
  }) {
    return UnifiedBottomBar(
      centerContent: _SaveButton(
        onPressed: onPressed,
        text: text,
        icon: icon,
        backgroundColor: backgroundColor,
        iconColor: iconColor,
        textColor: textColor,
      ),
      hideOnKeyboard: true,
    );
  }
}