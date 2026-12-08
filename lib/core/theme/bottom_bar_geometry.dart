import 'package:flutter/widgets.dart';

import 'responsive_helpers.dart';
import 'spacing.dart';

/// Size and position of the floating bottom bar.
///
/// The single source for everything that has to line up with the bar: the
/// main navigation bar, `UnifiedBottomBar`, the space content leaves under
/// the bar, and the chart baseline on training pages. Change the bar here and
/// all of them move together.
class BottomBarGeometry {
  const BottomBarGeometry._({required this.isSmallScreen});

  /// Geometry for the current screen width.
  factory BottomBarGeometry.of(BuildContext context) {
    return BottomBarGeometry._(
      isSmallScreen:
          MediaQuery.sizeOf(context).width < ResponsiveBreakpoints.smallMobile,
    );
  }

  /// Gap between the bottom safe-area edge and the bar.
  static const double bottomGap = AppSpacing.sm;

  /// How far a bar button's drop shadow falls below it. The shadow shifts
  /// where the eye reads the button's center; the chart baseline allows for it.
  static const double buttonShadowOffsetY = 4;

  /// Narrow phones get a slightly tighter bar.
  final bool isSmallScreen;

  /// Height of the bar's row.
  double get height => isSmallScreen ? 72 : 80;

  /// Horizontal inset of the outer buttons from the screen edge.
  double get sideInset => isSmallScreen ? AppSpacing.sm : AppSpacing.md;

  /// Diameter of the circular buttons and height of the center content.
  double get buttonSize => isSmallScreen
      ? AppSpacing.navButtonHeightSmall
      : AppSpacing.navButtonHeightStandard;

  /// Inset of the center slot from each edge of the bar.
  double get centerInset => isSmallScreen
      ? AppSpacing.navigationButtonSpacing
      : AppSpacing.buttonSpace;

  /// Width of the centre "Train" pill.
  static const double trainPillWidth = 168;

  /// Offset of the buttons from the top of the bar, centering them.
  double get buttonTop => (height - buttonSize) / 2;

  /// Distance from the bottom safe-area edge up to the buttons' center.
  double get buttonCenterAboveSafeArea => bottomGap + height / 2;

  /// Bottom space content must leave so the bar never covers it.
  double get contentClearance => bottomGap + height + AppSpacing.md;

  /// Bottom offset of the bar inside a full-screen [Stack].
  static double bottomOffset(BuildContext context) =>
      MediaQuery.viewPaddingOf(context).bottom + bottomGap;
}
