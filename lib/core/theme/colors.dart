import 'package:flutter/material.dart';

/// Brand and data colours that have no Material [ColorScheme] role.
///
/// Text, icons, outlines and errors come from `Theme.of(context).colorScheme`;
/// everything app-specific lives here. Transparency is applied at the call
/// site with `withValues(alpha: AppOpacity.*)`, so each colour exists once.
class AppColors {
  // --- Background -----------------------------------------------------------

  /// Top stop of the app background gradient (dark blue-grey).
  static const Color backgroundTop = Color(0xFF282B32);

  /// Bottom stop of the app background gradient (dark brown).
  static const Color backgroundBottom = Color(0xFF443E3B);

  /// The app background gradient, top to bottom.
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backgroundTop, backgroundBottom],
  );

  /// Card surface on the background (Home and insight cards, chart panels).
  static const Color cardSurface = Color(0xFF3B3E46);

  /// [cardSurface] at half strength, for tinted glass.
  static const Color glassOverlay = Color(0x803B3E46);

  /// Disabled fills and text.
  static const Color disabled = Color(0xFF808080);

  // --- Accent ---------------------------------------------------------------

  /// Brand accent orange (gradient borders, highlights, left-hand curves).
  static const Color accent = Color(0xFFFF6B35);

  /// Bottom stop of the playground gradient (red); top is [backgroundTop].
  static const Color playgroundEnd = Color(0xFFFF5449);

  // --- Gold (active state) ----------------------------------------------------

  /// Light gold for small accent text and marks on dark surfaces (>= 7:1).
  static const Color gold300 = Color(0xFFE3CC6E);

  /// Max Pull gold.
  static const Color gold500 = Color(0xFFA4903E);

  /// Active hand box gradient top. White text on it is >= 3.6:1.
  static const Color gold600 = Color(0xFF9A8636);

  /// Active hand box gradient bottom. White text on it is >= 5:1.
  static const Color gold700 = Color(0xFF7E6D2A);

  // --- Status -----------------------------------------------------------------

  /// In range, completed, success.
  static const Color success = Color(0xFF78F16D);

  /// Out of range, timers running out.
  static const Color danger = Color(0xFFF95A5A);

  /// Needs attention, nothing failed (warning snackbars and dialogs).
  static const Color warning = Color(0xFFFFC145);

  /// Rest between sets.
  static const Color rest = Color(0xFF007AFF);

  // --- Data -------------------------------------------------------------------

  /// Left hand force curves (same as [accent]).
  static const Color chartLeftHand = accent;

  /// Right hand force curves.
  static const Color chartRightHand = Color(0xFFA7E9A5);

  /// Rising phase metrics.
  static const Color metricRising = Color(0xFFFF9800);

  /// Sustainable force metrics.
  static const Color metricSustained = Color(0xFF4CAF50);

  /// Time near peak metrics.
  static const Color metricNearPeak = Color(0xFF2196F3);

  /// Contact strength metrics.
  static const Color metricContact = Color(0xFF9C27B0);

  /// Neutral data marks (no value, baseline, even split).
  static const Color metricNeutral = Color(0xFF9E9E9E);

  /// Session rating colours, from very easy to very hard.
  static const Color ratingVeryEasy = Color(0xFF43A047);
  static const Color ratingEasy = Color(0xFF8BC34A);
  static const Color ratingModerate = Color(0xFFFBC02D);
  static const Color ratingHard = Color(0xFFFB8C00);
  static const Color ratingVeryHard = Color(0xFFE53935);

  /// Gesture sensitivity profiles, gentle to firm.
  static const Color gestureGentle = Color(0xFF4CAF50);
  static const Color gestureStandard = Color(0xFFFF9800);
  static const Color gestureFirm = Color(0xFFF44336);

  // Private constructor to prevent instantiation
  const AppColors._();
}
