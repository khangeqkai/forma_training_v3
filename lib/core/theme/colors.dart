import 'package:flutter/material.dart';

/// Design system color constants
/// Provides consistent custom colors throughout the application
class AppColors {
  /// Glass effect overlay color with transparency
  /// Used for glassmorphism effects in UI components
  static const Color glassOverlay = Color.fromRGBO(59, 62, 70, 0.5);

  /// Active hand box gradient start (top). White text on it is >= 3.6:1.
  static const Color handActiveStart = Color(0xFF9A8636);

  /// Active hand box gradient end (bottom). White text on it is >= 5:1.
  static const Color handActiveEnd = Color(0xFF7E6D2A);

  /// Max Pull gradient color
  /// Used for Max Pull training mode background gradient
  static const Color maxPullGradient = Color(0xFFA4903E);

  /// Endurance target zone colors
  /// Green color used when current value is within the target zone
  static const Color enduranceTargetZoneInRange = Color(0x8078F16D);

  /// Red color used when current value is outside the target zone
  static const Color enduranceTargetZoneOutOfRange = Color(0x80F95A5A);

  /// Full opacity endurance colors for UI states
  /// Success green used for completed holds and success states
  static const Color enduranceSuccess = Color(0xFF78F16D);

  /// Warning red used for timers, depletion animations, and warnings
  static const Color enduranceWarning = Color(0xFFF95A5A);

  /// Rest blue colors for rest between sets
  /// Full opacity blue used for rest between sets UI elements
  static const Color enduranceRestBlue = Color(0xFF007AFF);

  /// Semi-transparent blue used for rest between sets backgrounds and zones
  static const Color enduranceRestBlueAlpha = Color(0x80007AFF);

  /// Chart colors for temporal data visualization
  /// Orange color used for left hand force curves
  static const Color chartLeftHand = Color(0xFFFF6B35);

  /// Light green color used for right hand force curves
  static const Color chartRightHand = Color(0xFFA7E9A5);

  /// Home and insight card surface.
  static const Color cardSurface = Color(0xFF3B3E46);

  /// Light gold for small accent text and marks on dark surfaces (>= 7:1).
  static const Color insightAccent = Color(0xFFE3CC6E);

  // Private constructor to prevent instantiation
  const AppColors._();
}
