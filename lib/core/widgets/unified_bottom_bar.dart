import 'keyboard_visibility_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'circular_icon_button.dart';
import '../theme/app_theme.dart';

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

  /// Whether the right button sizes itself (a labelled pill) instead of
  /// being a square the width of the bar's buttons.
  final bool rightButtonFitsContent;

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
    this.rightButtonFitsContent = false,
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
  ///
  /// While [isSaving] is true the Save button shows a spinner and is disabled,
  /// preventing a double-tap from launching a second concurrent save (which
  /// would write a duplicate program/profile). The back button stays enabled:
  /// it routes through a discard-confirmation dialog and acts as an escape
  /// hatch, so it must remain available during an in-flight save.
  factory UnifiedBottomBar.backAndSave({
    VoidCallback? onBack,
    required VoidCallback onSave,
    String saveText = 'Save Changes',
    IconData saveIcon = Icons.save,
    bool hideOnKeyboard = true,
    bool isSaving = false,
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
        isSaving: isSaving,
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
    String? skipLabel,
  }) {
    return UnifiedBottomBar(
      leftButton: CircularIconButton(
        icon: Icons.arrow_back,
        onPressed: onBack,
        isSelected: false,
        enableHapticFeedback: true,
      ),
      rightButtonFitsContent: skipLabel != null,
      rightButton: showSkip
          ? Opacity(
              opacity: onSkip != null ? 1.0 : 0.5,
              child: skipLabel == null
                  ? CircularIconButton(
                      icon: Icons.skip_next,
                      onPressed: onSkip,
                      isSelected: false,
                      enableHapticFeedback: onSkip != null,
                    )
                  : _LabelledPillButton(
                      icon: Icons.skip_next,
                      label: skipLabel,
                      onPressed: onSkip,
                    ),
            )
          : null,
    );
  }

  /// Back on the left, one labelled action pill on the right (e.g. "Finish"
  /// on max pull). The pill is the same one as "Skip rep" on workouts.
  factory UnifiedBottomBar.backAndAction({
    VoidCallback? onBack,
    required IconData icon,
    required String label,
    VoidCallback? onAction,
    Color? backIconColor,
  }) {
    return UnifiedBottomBar(
      leftButton: CircularIconButton(
        icon: Icons.arrow_back,
        onPressed: onBack,
        iconColor: backIconColor,
        isSelected: false,
        enableHapticFeedback: true,
      ),
      rightButtonFitsContent: true,
      rightButton: Opacity(
        opacity: onAction != null ? 1.0 : AppOpacity.x50,
        child: _LabelledPillButton(
          icon: icon,
          label: label,
          onPressed: onAction,
        ),
      ),
    );
  }

  /// Factory constructor for save/discard pattern
  ///
  /// While [isSaving] is true the Save button shows a spinner and both Save
  /// and Discard are disabled, preventing a double-tap from launching a second
  /// concurrent save (which would write a duplicate session).
  factory UnifiedBottomBar.saveOrDiscard({
    required VoidCallback onSave,
    required VoidCallback onDiscard,
    String saveText = 'Save',
    String discardText = 'Discard',
    bool isSaving = false,
  }) {
    return UnifiedBottomBar(
      centerContent: _SaveButton(
        onPressed: onSave,
        text: saveText,
        icon: Icons.save,
        isSaving: isSaving,
      ),
      // The X is named for long press and screen readers
      rightButton: Tooltip(
        message: discardText,
        child: CircularIconButton(
          icon: Icons.close,
          onPressed: isSaving ? null : onDiscard,
          isSelected: false,
          enableHapticFeedback: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Keyboard visibility check
    final keyboardVisible = KeyboardVisibilityScope.isVisible(context);
    if (hideOnKeyboard && keyboardVisible) {
      return const SizedBox.shrink();
    }

    final geometry = BottomBarGeometry.of(context);
    final containerHeight = customHeight ?? geometry.height;
    final buttonSize = geometry.buttonSize;
    final buttonTop = (containerHeight - buttonSize) / 2;
    final viewPadding = MediaQuery.viewPaddingOf(context);

    return Positioned(
      left: 0,
      right: 0,
      bottom: customBottomPadding ?? BottomBarGeometry.bottomOffset(context),
      child: Container(
        height: containerHeight,
        margin: EdgeInsets.symmetric(
          horizontal: showFloatingBackground ? geometry.sideInset : 0,
        ),
        child: Stack(
          children: [
            // Left button slot
            if (leftButton != null)
              Positioned(
                left: showFloatingBackground
                    ? 0
                    : (viewPadding.left + geometry.sideInset),
                top: buttonTop,
                width: buttonSize,
                height: buttonSize,
                child: leftButton!,
              ),

            // Center content slot
            if (centerContent != null)
              Positioned(
                left: geometry.centerInset,
                right: geometry.centerInset,
                top: buttonTop,
                height: buttonSize,
                child: Center(child: centerContent!),
              ),

            // Right button slot
            if (rightButton != null)
              Positioned(
                right: showFloatingBackground
                    ? 0
                    : (viewPadding.right + geometry.sideInset),
                top: buttonTop,
                width: rightButtonFitsContent ? null : buttonSize,
                height: buttonSize,
                child: rightButton!,
              ),
          ],
        ),
      ),
    );
  }
}

/// Internal save button widget used by the unified bar
/// Pill-shaped bar button with an icon and a text label, sized by
/// [BottomBarGeometry] so it lines up with the circular buttons.
class _LabelledPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const _LabelledPillButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final height = BottomBarGeometry.of(context).buttonSize;
    final radius = BorderRadius.circular(height / 2);

    return Semantics(
      button: true,
      label: label,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: AppOpacity.x10),
              blurRadius: 8,
              offset: const Offset(0, BottomBarGeometry.buttonShadowOffsetY),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onPressed!();
                  },
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: AppIconSizes.md, color: colorScheme.onSurface),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final IconData icon;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? textColor;
  final bool isSaving;

  const _SaveButton({
    required this.onPressed,
    required this.text,
    required this.icon,
    this.backgroundColor,
    this.iconColor,
    this.textColor,
    this.isSaving = false,
  });

  @override
  Widget build(BuildContext context) {
    final geometry = BottomBarGeometry.of(context);
    final isSmallScreen = geometry.isSmallScreen;
    final buttonWidth = geometry.centerWidth;
    final buttonHeight = geometry.buttonSize;
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Ensure button doesn't exceed available space
        final maxWidth = constraints.maxWidth;
        final finalWidth = maxWidth > buttonWidth ? buttonWidth : maxWidth;

        final foregroundColor = textColor ?? colorScheme.primary;

        return Opacity(
          opacity: isSaving ? 0.6 : 1.0,
          child: Container(
            width: finalWidth,
            height: buttonHeight,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  backgroundColor ?? AppColors.accent,
                  (backgroundColor ?? AppColors.accent)
                      .withValues(alpha: AppOpacity.x80),
                ],
              ),
              borderRadius: BorderRadius.circular(AppBorderRadius.xl),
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
              child: InkWell(
                onTap: isSaving ? null : onPressed,
                borderRadius: BorderRadius.circular(AppBorderRadius.xl),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isSaving)
                        SizedBox(
                          width: AppIconSizes.sm,
                          height: AppIconSizes.sm,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(foregroundColor),
                          ),
                        )
                      else
                        Icon(
                          icon,
                          color: iconColor ?? foregroundColor,
                          size: AppIconSizes.md,
                        ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        text,
                        style: (isSmallScreen
                                ? Theme.of(context).textTheme.labelLarge
                                : Theme.of(context).textTheme.bodyLarge)
                            ?.copyWith(
                              color: foregroundColor,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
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
    final effectiveOnPressed = onPressed ??
        (context != null ? () => Navigator.of(context).maybePop() : null);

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
