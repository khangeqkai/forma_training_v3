import 'package:flutter/material.dart';

/// Screen width breakpoints.
///
/// Layout numbers (spacing, radii, icon sizes) never scale with the screen:
/// a token is the size it draws at on every device. Breakpoints only choose
/// between layouts, and the text scale (`ResponsiveTextTheme`).
class ResponsiveBreakpoints {
  /// Narrow phones: below this width (360).
  static const double smallMobile = 360;

  /// Large phones: from this width (480).
  static const double largeMobile = 480;

  /// Tablets: from this width (600).
  static const double mobile = 600;

  /// Desktops: from this width (1024).
  static const double tablet = 1024;
}

/// Screen-size checks.
class ResponsiveUtils {
  /// Below the tablet breakpoint.
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < ResponsiveBreakpoints.mobile;
  }

  /// Between the tablet and desktop breakpoints.
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= ResponsiveBreakpoints.mobile &&
        width < ResponsiveBreakpoints.tablet;
  }

  /// At or above the desktop breakpoint.
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= ResponsiveBreakpoints.tablet;
  }

  /// Below the narrow-phone breakpoint.
  static bool isSmallMobile(BuildContext context) {
    return MediaQuery.of(context).size.width <
        ResponsiveBreakpoints.smallMobile;
  }

  /// At or above the large-phone breakpoint.
  static bool isLargeMobile(BuildContext context) {
    return MediaQuery.of(context).size.width >=
        ResponsiveBreakpoints.largeMobile;
  }

  /// Text scale for the screen width, applied once to the whole theme by
  /// `ResponsiveTextTheme`. Call sites never use it.
  static double responsiveFontScale(BuildContext context) {
    if (isDesktop(context)) {
      return 1.1;
    } else if (isTablet(context)) {
      return 1.05;
    } else if (isSmallMobile(context)) {
      return 0.95;
    } else {
      return 1.0;
    }
  }

  /// Max width for content on large screens.
  static double getMaxContentWidth(BuildContext context) {
    if (isDesktop(context)) {
      return 500.0;
    } else if (isTablet(context)) {
      return 450.0;
    } else {
      return double.infinity;
    }
  }

  /// Picks a layout for the screen size.
  ///
  /// Deliberately not orientation-based: some phone browsers shrink the page
  /// when the on-screen keyboard opens, which makes an upright phone look
  /// sideways. Swapping layouts at that moment rebuilds the focused text
  /// field and closes the keyboard.
  static Widget responsiveLayout(
    BuildContext context, {
    required Widget mobile,
    Widget? tablet,
    Widget? desktop,
  }) {
    // A wide screen without its own layout uses the mobile one, not the
    // tablet one.
    if (isDesktop(context)) {
      return desktop ?? mobile;
    } else if (isTablet(context)) {
      return tablet ?? mobile;
    } else {
      return mobile;
    }
  }
}
