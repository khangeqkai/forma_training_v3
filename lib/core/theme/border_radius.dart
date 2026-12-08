import 'package:flutter/material.dart';

/// Design system border radius constants
/// Provides consistent border radius values throughout the application
class AppBorderRadius {
  /// None - no border radius (0.0)
  static const double none = 0.0;

  /// Small border radius (8.0)
  static const double small = 8.0;

  /// Medium border radius (8.0)
  static const double medium = 8.0;

  /// Large border radius (16.0)
  static const double large = 16.0;

  /// Extra large border radius (16.0)
  static const double extraLarge = 16.0;

  /// Card border radius (24.0) - used for training cards
  static const double card = 24.0;

  /// Double extra large border radius (24.0)
  static const double xxLarge = 24.0;

  /// Button border radius (32.0) - used for rounded buttons
  static const double button = 32.0;

  /// Triple extra large border radius (32.0)
  static const double xxxLarge = 32.0;

  /// Full circular border radius (9999.0)
  static const double circular = 9999.0;

  // Private constructor to prevent instantiation
  const AppBorderRadius._();
}

/// BorderRadius using design system values
class AppBorderRadii {
  /// No border radius
  static const BorderRadius none =
      BorderRadius.all(Radius.circular(AppBorderRadius.none));

  /// Small border radius
  static const BorderRadius small =
      BorderRadius.all(Radius.circular(AppBorderRadius.small));

  /// Medium border radius
  static const BorderRadius medium =
      BorderRadius.all(Radius.circular(AppBorderRadius.medium));

  /// Large border radius
  static const BorderRadius large =
      BorderRadius.all(Radius.circular(AppBorderRadius.large));

  /// Extra large border radius
  static const BorderRadius extraLarge =
      BorderRadius.all(Radius.circular(AppBorderRadius.extraLarge));

  /// Card border radius
  static const BorderRadius card =
      BorderRadius.all(Radius.circular(AppBorderRadius.card));

  /// Double extra large border radius
  static const BorderRadius xxLarge =
      BorderRadius.all(Radius.circular(AppBorderRadius.xxLarge));

  /// Button border radius
  static const BorderRadius button =
      BorderRadius.all(Radius.circular(AppBorderRadius.button));

  /// Triple extra large border radius
  static const BorderRadius xxxLarge =
      BorderRadius.all(Radius.circular(AppBorderRadius.xxxLarge));

  /// Full circular border radius
  static const BorderRadius circular =
      BorderRadius.all(Radius.circular(AppBorderRadius.circular));

  /// Top only small border radius
  static const BorderRadius topSmall = BorderRadius.only(
    topLeft: Radius.circular(AppBorderRadius.small),
    topRight: Radius.circular(AppBorderRadius.small),
  );

  /// Top only medium border radius
  static const BorderRadius topMedium = BorderRadius.only(
    topLeft: Radius.circular(AppBorderRadius.medium),
    topRight: Radius.circular(AppBorderRadius.medium),
  );

  /// Top only large border radius
  static const BorderRadius topLarge = BorderRadius.only(
    topLeft: Radius.circular(AppBorderRadius.large),
    topRight: Radius.circular(AppBorderRadius.large),
  );

  /// Bottom only small border radius
  static const BorderRadius bottomSmall = BorderRadius.only(
    bottomLeft: Radius.circular(AppBorderRadius.small),
    bottomRight: Radius.circular(AppBorderRadius.small),
  );

  /// Bottom only medium border radius
  static const BorderRadius bottomMedium = BorderRadius.only(
    bottomLeft: Radius.circular(AppBorderRadius.medium),
    bottomRight: Radius.circular(AppBorderRadius.medium),
  );

  /// Bottom only large border radius
  static const BorderRadius bottomLarge = BorderRadius.only(
    bottomLeft: Radius.circular(AppBorderRadius.large),
    bottomRight: Radius.circular(AppBorderRadius.large),
  );

  // Private constructor to prevent instantiation
  const AppBorderRadii._();
}

/// Border widths.
abstract final class AppBorderWidth {
  /// Hairline border (1.0)
  static const double hairline = 1.0;
}
