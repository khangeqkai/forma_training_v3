import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Centralized service for showing consistent snackbars across the app.
///
/// Colours and text style come from the theme's snackbar theme.
class SnackBarService {
  /// Show success message
  static void showSuccess(BuildContext context, String message) {
    _showWithIcon(context, Icons.check_circle_outline, message,
        const Duration(seconds: 3));
  }

  /// Show error message
  static void showError(BuildContext context, String message) {
    _showWithIcon(
        context, Icons.error_outline, message, const Duration(seconds: 4));
  }

  /// Show info message
  static void showInfo(BuildContext context, String message,
      {Duration? duration}) {
    _showWithIcon(context, Icons.info_outline, message,
        duration ?? const Duration(seconds: 3));
  }

  /// Show loading message
  static void showLoading(BuildContext context, String message,
      {Duration? duration}) {
    _show(
      context,
      SnackBar(
        content: _row(
          const SizedBox(
            width: AppIconSizes.sm,
            height: AppIconSizes.sm,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          message,
        ),
        duration: duration ?? const Duration(seconds: 3),
      ),
    );
  }

  /// Show warning message
  static void showWarning(BuildContext context, String message) {
    _showWithIcon(context, Icons.warning_outlined, message,
        const Duration(seconds: 3));
  }

  /// Hide currently displayed snackbar
  static void hide(BuildContext context) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  /// Show simple message without icon
  static void showMessage(BuildContext context, String message,
      {Duration? duration}) {
    _show(
      context,
      SnackBar(
        content: Text(message),
        duration: duration ?? const Duration(seconds: 2),
      ),
    );
  }

  static void _showWithIcon(
    BuildContext context,
    IconData icon,
    String message,
    Duration duration,
  ) {
    _show(
      context,
      SnackBar(
        content: _row(
          Icon(
            icon,
            color: Theme.of(context).colorScheme.onSurface,
            size: AppIconSizes.md,
          ),
          message,
        ),
        duration: duration,
      ),
    );
  }

  static Widget _row(Widget leading, String message) {
    return Row(
      children: [
        leading,
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(message)),
      ],
    );
  }

  static void _show(BuildContext context, SnackBar snackBar) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
