import 'package:flutter/material.dart';

/// Design system typography constants
/// Provides consistent font sizes throughout the application
class AppFontSizes {
  /// Profile name font size (25.0)
  static const double profileNameLarge = 25.0;
  
  /// Profile subtitle font size (15.0) 
  static const double profileSubtitle = 15.0;
  
  /// Profile hashtag font size (12.0)
  static const double profileHashtag = 12.0;
  
  // Training specific font sizes
  /// Hand selection label font size (50.0) - large L/R labels in max pull mode
  static const double handSelectionLabel = 50.0;
  
  /// Title overlay small mobile font size (22.0) - for small mobile screens
  static const double titleOverlaySmall = 22.0;
  
  /// Title overlay standard font size (24.0) - for standard screens
  static const double titleOverlayStandard = 24.0;

  // Private constructor to prevent instantiation
  const AppFontSizes._();
}

/// Typography line height constants
class AppLineHeights {
  /// Compact line height (0.8) - for tight text layouts
  static const double compact = 0.8;
  
  /// Normal line height (1.0) - standard text spacing
  static const double normal = 1.0;
  
  /// Relaxed line height (1.2) - for better readability
  static const double relaxed = 1.2;

  // Private constructor to prevent instantiation
  const AppLineHeights._();
}

/// Text style extensions for theme integration
extension ThemeTextStyleExtensions on TextTheme {
  /// Profile name text style - large, bold, white
  TextStyle get profileNameLarge => const TextStyle(
    fontSize: AppFontSizes.profileNameLarge,
    fontWeight: FontWeight.bold,
    fontFamily: 'Montserrat',
  );
  
  /// Profile subtitle text style - medium, bold, white
  TextStyle get profileSubtitle => const TextStyle(
    fontSize: AppFontSizes.profileSubtitle,
    fontWeight: FontWeight.bold,
    fontFamily: 'Montserrat',
  );
  
  /// Profile hashtag text style - small, normal weight
  TextStyle get profileHashtag => const TextStyle(
    fontSize: AppFontSizes.profileHashtag,
    fontFamily: 'Poppins',
    height: AppLineHeights.compact,
  );
}