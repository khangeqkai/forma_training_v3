import 'package:flutter/material.dart';

/// Corner radius scale. Each step is a different size; use the nearest one.
///
/// A box inside a padded surface takes the surface's radius minus its
/// padding, so the two curves run parallel: a box inside a card (24 round,
/// 16 padding) is [insideCard] (8).
class AppBorderRadius {
  /// No rounding (0).
  static const double none = 0.0;

  /// Bars, pips and thin indicators (4).
  static const double xs = 4.0;

  /// Boxes inside cards, small buttons (8).
  static const double sm = 8.0;

  /// Form fields, nested cards (16).
  static const double md = 16.0;

  /// Cards, dialogs and sheets (24).
  static const double lg = 24.0;

  /// Large rounded buttons (32).
  static const double xl = 32.0;

  /// Pills and circles: fully rounded whatever the height.
  static const double full = 9999.0;

  /// A box inside a card: card radius ([lg]) minus card padding (16).
  static const double insideCard = sm;

  // Private constructor to prevent instantiation
  const AppBorderRadius._();
}

/// [BorderRadius] values for each step of [AppBorderRadius].
class AppBorderRadii {
  static const BorderRadius none =
      BorderRadius.all(Radius.circular(AppBorderRadius.none));
  static const BorderRadius xs =
      BorderRadius.all(Radius.circular(AppBorderRadius.xs));
  static const BorderRadius sm =
      BorderRadius.all(Radius.circular(AppBorderRadius.sm));
  static const BorderRadius md =
      BorderRadius.all(Radius.circular(AppBorderRadius.md));
  static const BorderRadius lg =
      BorderRadius.all(Radius.circular(AppBorderRadius.lg));
  static const BorderRadius xl =
      BorderRadius.all(Radius.circular(AppBorderRadius.xl));
  static const BorderRadius full =
      BorderRadius.all(Radius.circular(AppBorderRadius.full));
  static const BorderRadius insideCard =
      BorderRadius.all(Radius.circular(AppBorderRadius.insideCard));

  // Private constructor to prevent instantiation
  const AppBorderRadii._();
}

/// Border widths.
abstract final class AppBorderWidth {
  /// Glass card edge (0.5)
  static const double glass = 0.5;

  /// Hairline border (1.0)
  static const double hairline = 1.0;

  /// Emphasised border: selected state, gradient frames (2.0)
  static const double thick = 2.0;
}
