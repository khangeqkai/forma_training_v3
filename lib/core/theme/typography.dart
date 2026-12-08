import 'package:flutter/material.dart';

/// Design system typography constants with 8-point grid line heights
/// Font sizes paired with strategic line heights to ensure total heights divisible by 8
class AppFontSizes {
  // Strategic font scale for 8-point grid
  /// Extra small font (8.0) - use with comfortable line height for 16px total
  static const double xs = 8.0;
  
  /// Small font (16.0) - use with normal line height for 16px total  
  static const double sm = 16.0;
  
  /// Medium font (16.0) - use with normal line height for 16px total
  static const double md = 16.0;
  
  /// Medium-large font (16.0) - use with relaxed line height for 24px total
  static const double mdLg = 16.0;
  
  /// Large font (24.0) - use with normal line height for 24px total
  static const double lg = 24.0;
  
  /// Extra large font (24.0) - use with normal line height for 24px total
  static const double xl = 24.0;
  
  /// Double extra large font (32.0) - use with normal line height for 32px total
  static const double xxl = 32.0;
  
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
    height: AppLineHeights.normal, // 16px × 1.0 = 16px total (was 0.8, now properly aligned)
  );
}

/// Text sizes paired with the line height that puts each line on the 8px grid.
///
/// Always set both, so the line (font size × height) is a multiple of 8:
///
/// ```dart
/// style: textTheme.bodySmall?.copyWith(
///   fontSize: GridTypography.size12 * ResponsiveUtils.responsiveFontScale(context),
///   height: GridTypography.height12, // 12 × 16/12 = 16px line
/// )
/// ```
///
/// Keep an explicit `height:` instead only where a layout depends on a tight
/// line (big numeric readouts). Add a pair here for a new size.
abstract final class GridTypography {
  /// 8px text on a 16px line.
  static const double size8 = 8;
  static const double height8 = 16 / 8;

  /// 9px text on a 16px line.
  static const double size9 = 9;
  static const double height9 = 16 / 9;

  /// 10px text on a 16px line.
  static const double size10 = 10;
  static const double height10 = 16 / 10;

  /// 11px text on a 16px line.
  static const double size11 = 11;
  static const double height11 = 16 / 11;

  /// 12px text on a 16px line.
  static const double size12 = 12;
  static const double height12 = 16 / 12;

  /// 13px text on a 16px line.
  static const double size13 = 13;
  static const double height13 = 16 / 13;

  /// 14px text on a 16px line.
  static const double size14 = 14;
  static const double height14 = 16 / 14;

  /// 16px text on a 24px line.
  static const double size16 = 16;
  static const double height16 = 24 / 16;

  /// 18px text on a 24px line.
  static const double size18 = 18;
  static const double height18 = 24 / 18;

  /// 20px text on a 24px line.
  static const double size20 = 20;
  static const double height20 = 24 / 20;

  /// 22px text on a 24px line.
  static const double size22 = 22;
  static const double height22 = 24 / 22;

  /// 28px text on a 32px line.
  static const double size28 = 28;
  static const double height28 = 32 / 28;

  /// 30px text on a 40px line.
  static const double size30 = 30;
  static const double height30 = 40 / 30;

  /// 32px text on a 40px line.
  static const double size32 = 32;
  static const double height32 = 40 / 32;

  /// 36px text on a 40px line.
  static const double size36 = 36;
  static const double height36 = 40 / 36;

  /// 40px text on a 48px line.
  static const double size40 = 40;
  static const double height40 = 48 / 40;

  /// 48px text on a 56px line.
  static const double size48 = 48;
  static const double height48 = 56 / 48;

  /// 60px text on a 72px line.
  static const double size60 = 60;
  static const double height60 = 72 / 60;

  /// 72px text on a 80px line.
  static const double size72 = 72;
  static const double height72 = 80 / 72;

  /// 64px text on a 64px line (big numeric readouts).
  static const double size64 = 64;
  static const double height64 = 64 / 64;
}
