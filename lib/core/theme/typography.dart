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
/// - labelSmall: retired for app code; set to 12 / 16 for Material's widgets
abstract final class AppTextTheme {
  static const String fontFamily = 'Montserrat';

  // Each role carries the family itself, so styles taken straight from this
  // scale (button and chip themes) are Montserrat too, not the platform font.
  static TextStyle _style(double size, double line) => TextStyle(
      fontFamily: fontFamily, fontSize: size, height: line / size);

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
    // Not for app code (the design guard rejects it): Material's own widgets,
    // such as the date picker, read labelSmall, so it gets the 12px step
    // instead of Material's 11px default.
    labelSmall: _style(12, 16),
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
    TextStyle? scaled(TextStyle? style) =>
        style?.apply(fontSizeFactor: scale);
    // Button and chip themes hold their own label styles, so they are
    // scaled here as well as the text theme.
    ButtonStyle? button(ButtonStyle? style) => style?.copyWith(
          textStyle: style.textStyle == null
              ? null
              : WidgetStateProperty.resolveWith(
                  (states) => scaled(style.textStyle!.resolve(states)),
                ),
        );
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(fontSizeFactor: scale),
        chipTheme: theme.chipTheme.copyWith(
          labelStyle: scaled(theme.chipTheme.labelStyle),
        ),
        filledButtonTheme:
            FilledButtonThemeData(style: button(theme.filledButtonTheme.style)),
        outlinedButtonTheme: OutlinedButtonThemeData(
            style: button(theme.outlinedButtonTheme.style)),
        textButtonTheme:
            TextButtonThemeData(style: button(theme.textButtonTheme.style)),
      ),
      child: child,
    );
  }
}
