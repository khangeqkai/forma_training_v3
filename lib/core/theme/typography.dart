import 'package:flutter/material.dart';

import 'responsive_helpers.dart';


/// The type scale: every text style in the app is one of these roles.
///
/// Each role pairs a size with a line height that is a multiple of 8, so text
/// sits on the grid. Pick the role and change only weight or colour at the
/// call site:
///
/// ```dart
/// style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)
/// ```
///
/// Never set `fontSize` or `height` at a call site; screen-size scaling is
/// applied once to the whole theme by [ResponsiveTextTheme].
///
/// Size / line height of each role:
/// - displayLarge: 64 / 64 (big numeric readouts)
/// - displayMedium: 48 / 56
/// - displaySmall: 36 / 40
/// - headlineLarge: 32 / 40
/// - headlineMedium: 28 / 32
/// - headlineSmall: 24 / 32
/// - titleLarge: 20 / 24
/// - titleMedium: 16 / 24
/// - titleSmall: 14 / 16
/// - bodyLarge: 16 / 24
/// - bodyMedium: 14 / 16
/// - bodySmall: 12 / 16
/// - labelLarge: 14 / 16
/// - labelMedium: 12 / 16
/// - labelSmall: 10 / 16
abstract final class AppTextTheme {
  static const String fontFamily = 'Montserrat';

  static TextStyle _style(double size, double line) =>
      TextStyle(fontSize: size, height: line / size);

  /// Sizes and line heights only: weights and letter spacing come from the
  /// Material 3 defaults, colours from the colour scheme.
  static final TextTheme textTheme = TextTheme(
    displayLarge: _style(64, 64),
    displayMedium: _style(48, 56),
    displaySmall: _style(36, 40),
    headlineLarge: _style(32, 40),
    headlineMedium: _style(28, 32),
    headlineSmall: _style(24, 32),
    titleLarge: _style(20, 24),
    titleMedium: _style(16, 24),
    titleSmall: _style(14, 16),
    bodyLarge: _style(16, 24),
    bodyMedium: _style(14, 16),
    bodySmall: _style(12, 16),
    labelLarge: _style(14, 16),
    labelMedium: _style(12, 16),
    labelSmall: _style(10, 16),
  );
}

/// Scales every text style of the theme for the screen width, once.
///
/// Sits in `MaterialApp.builder` inside the web phone frame, so it sees the
/// width the app lays out at. Call sites never multiply font sizes.
class ResponsiveTextTheme extends StatelessWidget {
  const ResponsiveTextTheme({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scale = ResponsiveUtils.responsiveFontScale(context);
    if (scale == 1.0) return child;

    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(fontSizeFactor: scale),
      ),
      child: child,
    );
  }
}
