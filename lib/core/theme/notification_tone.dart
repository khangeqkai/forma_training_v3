import 'package:flutter/material.dart';

import 'colors.dart';

/// What a snackbar or dialog tells the user, shown by its icon colour.
///
/// Feedback uses these tones only. The brand orange ([AppColors.accent]) never
/// marks status: next to red and amber it reads as a warning.
enum NotificationTone {
  /// Neutral news or a question: white.
  info,

  /// Something finished or was saved: green.
  success,

  /// Something needs attention but nothing failed: amber.
  warning,

  /// Something failed: the theme's error red.
  error;

  /// The tone's colour.
  Color color(ColorScheme colorScheme) => switch (this) {
        info => colorScheme.onSurface,
        success => AppColors.success,
        warning => AppColors.warning,
        error => colorScheme.error,
      };

  /// The icon shown when the caller does not pick one.
  IconData get icon => switch (this) {
        info => Icons.info_outline,
        success => Icons.check_circle_outline,
        warning => Icons.warning_amber_rounded,
        error => Icons.error_outline,
      };
}
