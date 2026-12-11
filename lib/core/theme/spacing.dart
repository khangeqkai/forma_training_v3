import 'package:flutter/material.dart';

/// Spacing: the gaps between and inside things. Every step is on the
/// 8-point grid (4 for the tightest gap) and draws at this size on every
/// screen.
///
/// Spacing is for gaps only. A component's own size (a chart's height, a
/// bar's width) is a size token (`AppComponentSizes`, `AppComponentHeights`)
/// or a named `static const` on its widget, never a spacing step.
///
/// A gap in a column or row is written one way:
///
/// ```dart
/// const SizedBox(height: AppSpacing.md)
/// ```
class AppSpacing {
  /// 4: an icon and its label, a number and its unit.
  static const double xs = 4.0;

  /// 8: items inside a group.
  static const double sm = 8.0;

  /// 16: card padding, page padding, between cards.
  static const double md = 16.0;

  /// 24: dialog and notice padding, between groups.
  static const double lg = 24.0;

  /// 32: between page sections.
  static const double xl = 32.0;

  /// 48
  static const double xxl = 48.0;

  /// 64
  static const double xxxl = 64.0;

  /// Page padding and the gap under a page title (16).
  static const double pageContent = md;

  // Private constructor to prevent instantiation
  const AppSpacing._();
}

/// Edge insets using design system spacing
class AppEdgeInsets {
  /// All sides extra small padding
  static const EdgeInsets xs = EdgeInsets.all(AppSpacing.xs);

  /// All sides small padding
  static const EdgeInsets sm = EdgeInsets.all(AppSpacing.sm);

  /// All sides medium padding: data cards (`InsightCard`, list cards).
  static const EdgeInsets md = EdgeInsets.all(AppSpacing.md);

  /// All sides large padding: dialogs and notice cards.
  static const EdgeInsets lg = EdgeInsets.all(AppSpacing.lg);

  /// All sides extra large padding
  static const EdgeInsets xl = EdgeInsets.all(AppSpacing.xl);

  /// Horizontal small padding
  static const EdgeInsets horizontalSm =
      EdgeInsets.symmetric(horizontal: AppSpacing.sm);

  /// Horizontal medium padding
  static const EdgeInsets horizontalMd =
      EdgeInsets.symmetric(horizontal: AppSpacing.md);

  /// Horizontal large padding
  static const EdgeInsets horizontalLg =
      EdgeInsets.symmetric(horizontal: AppSpacing.lg);

  /// Vertical small padding
  static const EdgeInsets verticalSm =
      EdgeInsets.symmetric(vertical: AppSpacing.sm);

  /// Vertical medium padding
  static const EdgeInsets verticalMd =
      EdgeInsets.symmetric(vertical: AppSpacing.md);

  /// Vertical large padding
  static const EdgeInsets verticalLg =
      EdgeInsets.symmetric(vertical: AppSpacing.lg);

  /// Text padding inside a text input: with a 24px line of body text the
  /// field is exactly `AppComponentHeights.inputField` (56) tall.
  static const EdgeInsets formField = EdgeInsets.all(AppSpacing.md);

  /// Side padding of tap-to-pick fields, which take their height from
  /// `AppComponentHeights.inputField` instead of from padding.
  static const EdgeInsets formFieldHorizontal = horizontalMd;

  /// Padding of small text badges and tags (READ, WRITE, version labels).
  static const EdgeInsets badge = EdgeInsets.symmetric(
    horizontal: AppSpacing.sm,
    vertical: AppSpacing.xs / 2,
  );

  // Private constructor to prevent instantiation
  const AppEdgeInsets._();
}
