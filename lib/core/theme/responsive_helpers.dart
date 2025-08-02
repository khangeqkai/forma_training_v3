import 'package:flutter/material.dart';
import 'spacing.dart';

/// Responsive design breakpoints and utilities
class ResponsiveBreakpoints {
  /// Mobile breakpoint (up to 600px)
  static const double mobile = 600;

  /// Tablet breakpoint (600px - 1024px)
  static const double tablet = 1024;

  /// Desktop breakpoint (1024px+)
  static const double desktop = 1440;

  /// Small mobile breakpoint (up to 360px)
  static const double smallMobile = 360;

  /// Large mobile breakpoint (up to 480px)
  static const double largeMobile = 480;
}

/// Responsive utility functions
class ResponsiveUtils {
  /// Check if screen is mobile size
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < ResponsiveBreakpoints.mobile;
  }

  /// Check if screen is tablet size
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= ResponsiveBreakpoints.mobile &&
        width < ResponsiveBreakpoints.tablet;
  }

  /// Check if screen is desktop size
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= ResponsiveBreakpoints.tablet;
  }

  /// Check if screen is small mobile
  static bool isSmallMobile(BuildContext context) {
    return MediaQuery.of(context).size.width <
        ResponsiveBreakpoints.smallMobile;
  }

  /// Check if screen is large mobile
  static bool isLargeMobile(BuildContext context) {
    return MediaQuery.of(context).size.width >=
        ResponsiveBreakpoints.largeMobile;
  }

  /// Get responsive padding based on screen size (8-point grid aligned)
  static EdgeInsets responsivePadding(BuildContext context) {
    if (isDesktop(context)) {
      return AppEdgeInsets.xl; // 32px
    } else if (isTablet(context)) {
      return AppEdgeInsets.lg; // 24px
    } else if (isSmallMobile(context)) {
      return AppEdgeInsets.md; // 16px
    } else {
      return const EdgeInsets.all(AppSpacing.lg); // 24px (was 20px, now grid-aligned)
    }
  }

  /// Get responsive button height based on screen size
  static double responsiveButtonHeight(BuildContext context) {
    if (isDesktop(context)) {
      return 72.0;
    } else if (isTablet(context)) {
      return 64.0;
    } else if (isSmallMobile(context)) {
      return 48.0;
    } else {
      return 56.0;
    }
  }

  /// Get responsive icon size based on screen size
  static double responsiveIconSize(BuildContext context, double baseSize) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / ResponsiveBreakpoints.mobile;
    return (baseSize * scaleFactor).clamp(baseSize * 0.8, baseSize * 1.5);
  }

  /// Get responsive border radius based on screen size
  static double responsiveBorderRadius(
      BuildContext context, double baseRadius) {
    if (isDesktop(context)) {
      return baseRadius * 1.2;
    } else if (isTablet(context)) {
      return baseRadius * 1.1;
    } else if (isSmallMobile(context)) {
      return baseRadius * 0.9;
    } else {
      return baseRadius;
    }
  }

  /// Get responsive font size multiplier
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

  /// Get responsive spacing based on screen size
  static double responsiveSpacing(BuildContext context, double baseSpacing) {
    if (isDesktop(context)) {
      return baseSpacing * 1.3;
    } else if (isTablet(context)) {
      return baseSpacing * 1.15;
    } else if (isSmallMobile(context)) {
      return baseSpacing * 0.85;
    } else {
      return baseSpacing;
    }
  }

  /// Get max width for content on large screens
  static double getMaxContentWidth(BuildContext context) {
    if (isDesktop(context)) {
      return 500.0;
    } else if (isTablet(context)) {
      return 450.0;
    } else {
      return double.infinity;
    }
  }

  /// Check if device is in landscape mode
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  /// Get appropriate layout for screen size and orientation
  static Widget responsiveLayout(
    BuildContext context, {
    required Widget mobile,
    Widget? tablet,
    Widget? desktop,
    Widget? mobileLandscape,
  }) {
    if (isLandscape(context) && mobileLandscape != null) {
      return mobileLandscape;
    }

    if (isDesktop(context) && desktop != null) {
      return desktop;
    } else if (isTablet(context) && tablet != null) {
      return tablet;
    } else {
      return mobile;
    }
  }
}
