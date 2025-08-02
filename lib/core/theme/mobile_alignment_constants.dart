import 'package:flutter/material.dart';
import 'responsive_helpers.dart';
import 'spacing.dart';

/// Mobile-specific alignment constants and utilities
/// Based on playground page implementation patterns
class MobileAlignmentConstants {
  /// Back button positioning constants
  static const double backButtonBottomSpacing = 8.0;
  static const double backButtonExtraSpacing = 15.0;
  static const double backButtonShadowOffset = 4.0;
  static const double chartInternalPadding = 16.0;

  /// Total back button bottom from SafeArea
  static const double backButtonBottomFromSafeArea =
      backButtonBottomSpacing + backButtonExtraSpacing; // 23.0

  /// Mobile screen size thresholds (following playground pattern)
  static const double smallScreenThreshold = 360.0;

  /// Button sizes for mobile devices (now using AppSpacing constants)
  static double get smallScreenButtonSize => AppSpacing.navButtonHeightSmall;
  static double get standardButtonSize => AppSpacing.navButtonHeightStandard;
}

/// Mobile alignment utility functions
class MobileAlignmentUtils {
  /// Get button size based on screen width (playground pattern)
  static double getButtonSize(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return screenWidth < MobileAlignmentConstants.smallScreenThreshold
        ? MobileAlignmentConstants.smallScreenButtonSize
        : MobileAlignmentConstants.standardButtonSize;
  }

  /// Calculate back button visual center from SafeArea bottom
  /// This matches the playground page calculation exactly
  static double calculateBackButtonVisualCenter(BuildContext context) {
    final buttonSize = getButtonSize(context);

    // Calculate geometric center
    final geometricCenter =
        MobileAlignmentConstants.backButtonBottomFromSafeArea +
            (buttonSize / 2);

    // Adjust for visual appearance (shadow offset + chart internal padding)
    final visualCenter = geometricCenter -
        MobileAlignmentConstants.backButtonShadowOffset -
        MobileAlignmentConstants.chartInternalPadding;

    return visualCenter;
  }

  /// Get mobile-optimized chart padding
  static EdgeInsets getChartPadding(BuildContext context) {
    return EdgeInsets.all(ResponsiveUtils.responsiveSpacing(
        context, MobileAlignmentConstants.chartInternalPadding));
  }

  /// Get mobile-optimized aspect ratio for charts
  static double getChartAspectRatio(BuildContext context) {
    if (ResponsiveUtils.isSmallMobile(context)) {
      return 1.8; // Slightly more square for small screens
    }
    return 2.0; // Standard 2:1 ratio
  }

  /// Check if screen should use small mobile layout
  static bool isSmallMobileScreen(BuildContext context) {
    return MediaQuery.of(context).size.width <
        MobileAlignmentConstants.smallScreenThreshold;
  }
}
