/// Opacity scale for `color.withValues(alpha: ...)`.
///
/// Use a step from this scale instead of a typed number; pick the nearest step
/// when a design calls for something in between. The hand box values at the
/// bottom are tuned for that one component.
class AppOpacity {
  /// 0.05: barely-there fills on glass.
  static const double x05 = 0.05;

  /// 0.1: faint fills and hairline borders.
  static const double x10 = 0.1;

  /// 0.15
  static const double x15 = 0.15;

  /// 0.2: subtle borders, inactive tracks.
  static const double x20 = 0.2;

  /// 0.3: dividers, chart grid lines, soft shadows.
  static const double x30 = 0.3;

  /// 0.4
  static const double x40 = 0.4;

  /// 0.5: disabled controls, half-strength tints.
  static const double x50 = 0.5;

  /// 0.6: muted text.
  static const double x60 = 0.6;

  /// 0.7: secondary text.
  static const double x70 = 0.7;

  /// 0.8: strong secondary text.
  static const double x80 = 0.8;

  /// 0.9: near-opaque fills.
  static const double x90 = 0.9;

  /// Disabled controls.
  static const double disabled = x50;

  // Hand box (structured training) alphas
  /// Active hand box shadow alpha (0.35)
  static const double handShadow = 0.35;

  /// Inactive hand box fill alpha (0.04)
  static const double handInactiveFill = 0.04;

  /// Inactive hand box border alpha (0.14)
  static const double handInactiveBorder = 0.14;

  /// Inactive hand box content opacity (0.4)
  static const double handInactiveContent = x40;

  /// Lit set pip alpha in the active hand box (0.95)
  static const double pipLitActive = 0.95;

  /// Lit set pip alpha in the inactive hand box (0.35)
  static const double pipLitInactive = 0.35;

  /// Unlit set pip alpha in the active hand box (0.28)
  static const double pipDimActive = 0.28;

  /// Unlit set pip alpha in the inactive hand box (0.12)
  static const double pipDimInactive = 0.12;

  // Private constructor to prevent instantiation
  const AppOpacity._();
}
