import 'package:flutter/material.dart';

/// Design system typography constants with 8-point grid line heights
/// Font sizes paired with strategic line heights to ensure total heights divisible by 8
class AppFontSizes {
  // Strategic font scale for 8-point grid
  /// Extra small font (12.0) - use with comfortable line height for 16px total
  static const double xs = 12.0;
  
  /// Small font (14.0) - use with strategic line height for 16px total  
  static const double sm = 14.0;
  
  /// Medium font (16.0) - use with normal line height for 16px total
  static const double md = 16.0;
  
  /// Medium-large font (18.0) - use with comfortable line height for 24px total
  static const double mdLg = 18.0;
  
  /// Large font (20.0) - use with balanced line height for 24px total
  static const double lg = 20.0;
  
  /// Extra large font (24.0) - use with normal line height for 24px total
  static const double xl = 24.0;
  
  /// Double extra large font (28.0) - use with strategic line height for 32px total
  static const double xxl = 28.0;
  
  /// Triple extra large font (32.0) - use with normal line height for 32px total
  static const double xxxl = 32.0;
  
  /// Huge font (40.0) - use with balanced line height for 48px total
  static const double huge = 40.0;
  
  /// Massive font (48.0) - use with normal line height for 48px total
  static const double massive = 48.0;
  
  // Legacy font sizes (updated for 8-point grid)
  /// Profile name font size (24.0)
  static const double profileNameLarge = 24.0;
  
  /// Profile subtitle font size (16.0) 
  static const double profileSubtitle = 16.0;
  
  /// Profile hashtag font size (16.0)
  static const double profileHashtag = 16.0;
  
  // Training specific font sizes
  /// Hand selection label font size (48.0) - large L/R labels in max pull mode
  static const double handSelectionLabel = 48.0;
  
  /// Title overlay small mobile font size (24.0) - for small mobile screens
  static const double titleOverlaySmall = 24.0;
  
  /// Title overlay standard font size (24.0) - for standard screens
  static const double titleOverlayStandard = 24.0;

  // Private constructor to prevent instantiation
  const AppFontSizes._();
}

/// Typography line height constants for 8-point grid alignment
/// Line heights are calculated to ensure total height (font size × line height) is divisible by 8
class AppLineHeights {
  /// Tight line height (1.0) - for compact layouts, ensures exact font size total
  static const double tight = 1.0;
  
  /// Normal line height (1.0) - standard text spacing, maintains 8-point grid
  static const double normal = 1.0;
  
  /// Comfortable line height (1.33) - for better readability
  /// Works with: 12px→16px, 18px→24px, 24px→32px
  static const double comfortable = 1.33;
  
  /// Relaxed line height (1.5) - for maximum readability
  /// Works with: 16px→24px, 32px→48px
  static const double relaxed = 1.5;
  
  /// Custom line height (1.14) - strategic alignment
  /// Works with: 14px→16px, 28px→32px, 42px→48px
  static const double strategic = 1.14;
  
  /// Custom line height (1.2) - balanced spacing
  /// Works with: 20px→24px, 40px→48px
  static const double balanced = 1.2;

  // Private constructor to prevent instantiation
  const AppLineHeights._();
}

/// Text style extensions for theme integration
extension ThemeTextStyleExtensions on TextTheme {
  /// Profile name text style - large, bold, 24px total height
  TextStyle get profileNameLarge => const TextStyle(
    fontSize: AppFontSizes.profileNameLarge,
    fontWeight: FontWeight.bold,
    fontFamily: 'Montserrat',
    height: AppLineHeights.normal, // 24px × 1.0 = 24px total
  );
  
  /// Profile subtitle text style - medium, bold, 16px total height
  TextStyle get profileSubtitle => const TextStyle(
    fontSize: AppFontSizes.profileSubtitle,
    fontWeight: FontWeight.bold,
    fontFamily: 'Montserrat',
    height: AppLineHeights.normal, // 16px × 1.0 = 16px total
  );
  
  /// Profile hashtag text style - small, normal weight, 16px total height
  TextStyle get profileHashtag => const TextStyle(
    fontSize: AppFontSizes.profileHashtag,
    fontFamily: 'Poppins',
    height: AppLineHeights.normal, // 16px × 1.0 = 16px total (was 0.8, now properly aligned)
  );
}

/// 8-Point Grid Typography Helper
/// Pre-calculated font + line height combinations that ensure 8-point grid alignment
class GridTypography {
  // 16px total height combinations
  /// 12px font with comfortable line height = 16px total
  static const TextStyle text12Comfortable = TextStyle(
    fontSize: AppFontSizes.xs,
    height: AppLineHeights.comfortable, // 12 × 1.33 = 16px total
    fontFamily: 'Montserrat',
  );
  
  /// 14px font with strategic line height = 16px total
  static const TextStyle text14Strategic = TextStyle(
    fontSize: AppFontSizes.sm,
    height: AppLineHeights.strategic, // 14 × 1.14 = 16px total
    fontFamily: 'Montserrat',
  );
  
  /// 16px font with normal line height = 16px total
  static const TextStyle text16Normal = TextStyle(
    fontSize: AppFontSizes.md,
    height: AppLineHeights.normal, // 16 × 1.0 = 16px total
    fontFamily: 'Montserrat',
  );
  
  // 24px total height combinations
  /// 16px font with relaxed line height = 24px total
  static const TextStyle text16Relaxed = TextStyle(
    fontSize: AppFontSizes.md,
    height: AppLineHeights.relaxed, // 16 × 1.5 = 24px total
    fontFamily: 'Montserrat',
  );
  
  /// 18px font with comfortable line height = 24px total
  static const TextStyle text18Comfortable = TextStyle(
    fontSize: AppFontSizes.mdLg,
    height: AppLineHeights.comfortable, // 18 × 1.33 = 24px total
    fontFamily: 'Montserrat',
  );
  
  /// 20px font with balanced line height = 24px total
  static const TextStyle text20Balanced = TextStyle(
    fontSize: AppFontSizes.lg,
    height: AppLineHeights.balanced, // 20 × 1.2 = 24px total
    fontFamily: 'Montserrat',
  );
  
  /// 24px font with normal line height = 24px total
  static const TextStyle text24Normal = TextStyle(
    fontSize: AppFontSizes.xl,
    height: AppLineHeights.normal, // 24 × 1.0 = 24px total
    fontFamily: 'Montserrat',
  );
  
  // 32px total height combinations
  /// 28px font with strategic line height = 32px total
  static const TextStyle text28Strategic = TextStyle(
    fontSize: AppFontSizes.xxl,
    height: AppLineHeights.strategic, // 28 × 1.14 = 32px total
    fontFamily: 'Montserrat',
  );
  
  /// 32px font with normal line height = 32px total
  static const TextStyle text32Normal = TextStyle(
    fontSize: AppFontSizes.xxxl,
    height: AppLineHeights.normal, // 32 × 1.0 = 32px total
    fontFamily: 'Montserrat',
  );
  
  // 48px total height combinations
  /// 40px font with balanced line height = 48px total
  static const TextStyle text40Balanced = TextStyle(
    fontSize: AppFontSizes.huge,
    height: AppLineHeights.balanced, // 40 × 1.2 = 48px total
    fontFamily: 'Montserrat',
  );
  
  /// 48px font with normal line height = 48px total
  static const TextStyle text48Normal = TextStyle(
    fontSize: AppFontSizes.massive,
    height: AppLineHeights.normal, // 48 × 1.0 = 48px total
    fontFamily: 'Montserrat',
  );

  // Private constructor to prevent instantiation
  const GridTypography._();
}