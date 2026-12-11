import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shows every snackbar in the app.
///
/// All snackbars sit on the theme's card surface; the icon's colour says what
/// happened ([NotificationTone]): green success, amber warning, red error,
/// white info. Never colour a whole snackbar.
class SnackBarService {
  static const Duration _short = Duration(seconds: 3);
  static const Duration _long = Duration(seconds: 4);

  /// Something finished or was saved. [action] offers a way back, such as
  /// "Undo".
  static void showSuccess(BuildContext context, String message,
      {Duration duration = _short, SnackBarAction? action}) {
    _showTone(context, NotificationTone.success, message, duration,
        action: action);
  }

  /// Something failed. [action] offers a way out, such as "Try again".
  static void showError(BuildContext context, String message,
      {SnackBarAction? action}) {
    _showTone(context, NotificationTone.error, message, _long, action: action);
  }

  /// Something needs attention but nothing failed.
  static void showWarning(BuildContext context, String message) {
    _showTone(context, NotificationTone.warning, message, _short);
  }

  /// Neutral news.
  static void showInfo(BuildContext context, String message,
      {Duration duration = _short}) {
    _showTone(context, NotificationTone.info, message, duration);
  }

  /// Work in progress, with a spinner.
  static void showLoading(BuildContext context, String message,
      {Duration duration = _short}) {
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
        duration: duration,
      ),
    );
  }

  /// Hide the snackbar on screen.
  static void hide(BuildContext context) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  static void _showTone(
    BuildContext context,
    NotificationTone tone,
    String message,
    Duration duration, {
    SnackBarAction? action,
  }) {
    if (!context.mounted) return;
    _show(
      context,
      SnackBar(
        content: _row(
          Icon(
            tone.icon,
            color: tone.color(Theme.of(context).colorScheme),
            size: AppIconSizes.md,
          ),
          message,
        ),
        duration: duration,
        action: action,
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
