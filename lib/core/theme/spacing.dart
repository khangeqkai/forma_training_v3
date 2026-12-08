import 'package:flutter/material.dart';

/// Design system spacing constants
/// Provides consistent spacing values throughout the application
class AppSpacing {
  /// Extra small spacing (4.0)
  static const double xs = 4.0;

  /// Small spacing (8.0)
  static const double sm = 8.0;

  /// Small-medium spacing (16.0) - for tight groupings like icon + text
  static const double smMd = 16.0;

  /// Medium spacing (16.0)
  static const double md = 16.0;

  /// Large spacing (24.0)
  static const double lg = 24.0;

  /// Extra large spacing (32.0)
  static const double xl = 32.0;

  /// Double extra large spacing (48.0)
  static const double xxl = 48.0;

  /// Triple extra large spacing (64.0)
  static const double xxxl = 64.0;

  // Custom spacing values found in source of truth pages
  /// Page content spacing (16.0) - used for consistent page padding
  static const double pageContent = 16.0;
  
  /// Center-slot inset of the bottom bar on standard screens
  static const double buttonSpace = 56.0;
  
  /// Center-slot inset of the bottom bar on small screens (see [buttonSpace])
  static const double navigationButtonSpacing = 48.0;
  
  /// Chart baseline adjustment (40.0) - spacing for chart alignment
  static const double chartBaseline = 40.0;
  
  /// Navigation center button width for small screens
  static const double navCenterWidthSmall = 168.0;
  
  /// Navigation center button width for standard screens  
  static const double navCenterWidthStandard = 184.0;
  
  /// Navigation button height for small screens
  static const double navButtonHeightSmall = 48.0;
  
  /// Navigation button height for standard screens
  static const double navButtonHeightStandard = 48.0;

  // Profile specific dimensions
  /// Profile image size (88.0) - standard profile image diameter
  static const double profileImageSize = 88.0;
  
  /// Profile icon size (56.0) - icon size within profile image container
  static const double profileIconSize = 56.0;
  
  /// Profile edit icon size (24.0) - edit button icon size
  static const double profileEditIconSize = 24.0;
  
  // Training specific dimensions
  /// Hand selection container height (176.0) - L/R container height in max pull mode
  static const double containerHeight = 176.0;
  
  /// Backdrop filter blur radius (16.0) - blur effect for hand selection containers
  static const double blurRadius = 16.0;

  // Private constructor to prevent instantiation
  const AppSpacing._();
}

/// Edge insets using design system spacing
class AppEdgeInsets {
  /// All sides extra small padding
  static const EdgeInsets xs = EdgeInsets.all(AppSpacing.xs);

  /// All sides small padding
  static const EdgeInsets sm = EdgeInsets.all(AppSpacing.sm);

  /// All sides medium padding
  static const EdgeInsets md = EdgeInsets.all(AppSpacing.md);

  /// All sides large padding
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

/// SizedBox widgets using design system spacing
class AppSizedBox {
  /// Extra small height spacing
  static const SizedBox heightXs = SizedBox(height: AppSpacing.xs);

  /// Small height spacing
  static const SizedBox heightSm = SizedBox(height: AppSpacing.sm);

  /// Medium height spacing
  static const SizedBox heightMd = SizedBox(height: AppSpacing.md);

  /// Large height spacing
  static const SizedBox heightLg = SizedBox(height: AppSpacing.lg);

  /// Extra large height spacing
  static const SizedBox heightXl = SizedBox(height: AppSpacing.xl);

  /// Extra small width spacing
  static const SizedBox widthXs = SizedBox(width: AppSpacing.xs);

  /// Small width spacing
  static const SizedBox widthSm = SizedBox(width: AppSpacing.sm);

  /// Medium width spacing
  static const SizedBox widthMd = SizedBox(width: AppSpacing.md);

  /// Large width spacing
  static const SizedBox widthLg = SizedBox(width: AppSpacing.lg);

  /// Extra large width spacing
  static const SizedBox widthXl = SizedBox(width: AppSpacing.xl);

  // Private constructor to prevent instantiation
  const AppSizedBox._();
}
