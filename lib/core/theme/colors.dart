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

  /// Grey fill of the floating controls on the gradient: bottom bar
  /// buttons, the navigation bar, circular icon buttons. Not a page or
  /// dialog background (the theme's `surface` is dark).
  static const Color control = Color(0xFF7D7D7D);

  // --- Text -------------------------------------------------------------------
  // Text is white (`colorScheme.onSurface`) or one of these two quieter
  // steps. Never fade text with an alpha at the call site.

  /// Secondary text: subtitles, messages, labels (white 70%; 6.2:1 on a card).
  static const Color textSecondary = Color(0xB3FFFFFF);

  /// Tertiary text: captions, hints, units (white 60%; 5.0:1 on a card).
  static const Color textTertiary = Color(0x99FFFFFF);

  // --- Accent ---------------------------------------------------------------

  /// Brand accent orange (gradient borders, highlights, left-hand curves).
  static const Color accent = Color(0xFFFF6B35);

  /// Full-screen red in Playground and max pull until the first pull: the
  /// "pull now" cue. It fades out once the athlete pulls.
  static const Color pullCue = Color(0xFFFF5449);

  // --- Gold (active state) ----------------------------------------------------

  /// Light gold for small accent text and marks on dark surfaces (>= 7:1).
  static const Color gold300 = Color(0xFFE3CC6E);

  /// Max Pull gold.
  static const Color gold500 = Color(0xFFA4903E);

  /// Rep-done readout and insight highlights. White text on it is >= 3.6:1,
  /// so only large text goes on it.
  static const Color gold600 = Color(0xFF9A8636);

  /// Active hand box gradient top. White text on it is >= 5:1.
  static const Color gold700 = Color(0xFF7E6D2A);

  /// Active hand box gradient bottom. White text on it is >= 7:1.
  static const Color gold800 = Color(0xFF655722);

  // --- Status -----------------------------------------------------------------

  /// In range, completed, success.
  static const Color success = Color(0xFF78F16D);

  /// The app's only red: errors, failed reps, under target, destructive
  /// actions. It is the theme's `colorScheme.error`. As text it is 4.7:1 on a
  /// card; text on a red fill is `colorScheme.onError` (black).
  static const Color danger = Color(0xFFFF8A80);

  /// Needs attention, nothing failed (warning snackbars and dialogs).
  static const Color warning = Color(0xFFFFC145);

  /// Rest between sets.
  static const Color rest = Color(0xFF007AFF);

  // --- Hold zone background -----------------------------------------------------
  // Bottom stop of the live training background during a hold: the zone
  // colour mixed 35% into [backgroundBottom], so the white force line and the
  // target band stay readable on it (white >= 4.5:1).

  /// On target ([success] tint).
  static const Color zoneOnTarget = Color(0xFF567D4D);

  /// Under target ([danger] tint).
  static const Color zoneUnder = Color(0xFF855953);

  /// Over target ([warning] tint).
  static const Color zoneOver = Color(0xFF856C3F);

  // --- Data -------------------------------------------------------------------

  /// Left hand force curves (same as [accent]).
  static const Color chartLeftHand = accent;

  /// Right hand force curves.
  static const Color chartRightHand = Color(0xFFA7E9A5);

  // Metric hues are muted and kept clear of [accent] and the status colours,
  // so a chart never reads as "on target" or "warning".

  /// Rising phase metrics.
  static const Color metricRising = Color(0xFF7FB2FF);

  /// Sustainable force metrics.
  static const Color metricSustained = Color(0xFF6FD3C1);

  /// Time near peak metrics.
  static const Color metricNearPeak = Color(0xFFC59BFF);

  /// Contact strength metrics.
  static const Color metricContact = Color(0xFFF2A6C8);

  /// Neutral data marks (no value, baseline, even split).
  static const Color metricNeutral = Color(0xFF8E9099);

  /// Session rating colours, very easy to very hard: one sand ramp ordered by
  /// lightness, not traffic-light colours (green and red mean on target and
  /// failed on the training screen).
  static const Color ratingVeryEasy = Color(0xFF737680);
  static const Color ratingEasy = Color(0xFF8E8A7B);
  static const Color ratingModerate = Color(0xFFA39675);
  static const Color ratingHard = Color(0xFFC6B07A);
  static const Color ratingVeryHard = Color(0xFFE9CB80);

  /// Gesture sensitivity profiles, gentle to firm: steps of the rating ramp.
  static const Color gestureGentle = ratingEasy;
  static const Color gestureStandard = ratingHard;
  static const Color gestureFirm = ratingVeryHard;

  // Private constructor to prevent instantiation
  const AppColors._();
}
