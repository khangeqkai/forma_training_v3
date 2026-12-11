import 'package:flutter/material.dart';

import 'responsive_helpers.dart';


/// The type scale: every text style in the app is one of these roles.
///
/// Each role pairs a size, a line height on the 4px grid and a weight. Pick
/// the role and change only colour at the call site; to stress a few words
/// inside body or label text, use [AppFontWeight.emphasis]:
///
/// ```dart
/// style: textTheme.bodySmall?.copyWith(fontWeight: AppFontWeight.emphasis)
/// ```
///
/// Never set `fontSize`, `height` or another weight at a call site;
/// screen-size scaling is applied once to the whole theme by
/// [ResponsiveTextTheme].
///
/// Size / line height / weight of each role:
/// - displayLarge: 64 / 64 / 700 (big numbers: hand boxes, countdowns)
/// - displayMedium: 48 / 56 / 700 (a card's hero number)
/// - displaySmall: 40 / 48 / 700
/// - headlineLarge: 32 / 40 / 700
/// - headlineMedium: 28 / 32 / 700 (page titles)
/// - headlineSmall: 24 / 32 / 700 (dialog titles)
/// - titleLarge: 20 / 24 / 700 (card titles)
/// - titleMedium: 16 / 24 / 600 (list rows, section titles)
/// - titleSmall: 14 / 20 / 600
/// - bodyLarge: 16 / 24 / 400
/// - bodyMedium: 14 / 20 / 400 (sentences: messages, notices)
/// - bodySmall: 12 / 16 / 400
/// - labelLarge: 14 / 16 / 500 (buttons, chips)
/// - labelMedium: 12 / 16 / 500
/// - labelSmall: retired for app code; set to 12 / 16 for Material's widgets
///
/// The live training readout is [AppTextTheme.readout] (56 / 72 / 700),
/// [AppTextTheme.readoutImperial] (48 / 72) when the unit is lbs.
abstract final class AppTextTheme {
  static const String fontFamily = 'Montserrat';

  // Each role carries the family itself, so styles taken straight from this
  // scale (button and chip themes) are Montserrat too, not the platform font.
  static TextStyle _style(double size, double line, FontWeight weight) =>
      TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        height: line / size,
        fontWeight: weight,
      );

  static const FontWeight _bold = FontWeight.w700;
  static const FontWeight _semibold = FontWeight.w600;
  static const FontWeight _medium = FontWeight.w500;
  static const FontWeight _regular = FontWeight.w400;

  /// Sizes, line heights and weights; letter spacing comes from the
  /// Material 3 defaults, colours from the colour scheme.
  static final TextTheme textTheme = TextTheme(
    displayLarge: _style(64, 64, _bold),
    displayMedium: _style(48, 56, _bold),
    displaySmall: _style(40, 48, _bold),
    headlineLarge: _style(32, 40, _bold),
    headlineMedium: _style(28, 32, _bold),
    headlineSmall: _style(24, 32, _bold),
    titleLarge: _style(20, 24, _bold),
    titleMedium: _style(16, 24, _semibold),
    titleSmall: _style(14, 20, _semibold),
    bodyLarge: _style(16, 24, _regular),
    bodyMedium: _style(14, 20, _regular),
    bodySmall: _style(12, 16, _regular),
    labelLarge: _style(14, 16, _medium),
    labelMedium: _style(12, 16, _medium),
    // Not for app code (the design guard rejects it): Material's own widgets,
    // such as the date picker, read labelSmall, so it gets the 12px step
    // instead of Material's 11px default.
    labelSmall: _style(12, 16, _medium),
  );

  /// The live training readout (kg): 56 / 72, bold, tabular figures so the
  /// unit never moves as the number changes.
  static final TextStyle readout = _style(56, 72, _bold)
      .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// The live training readout in lbs, one step smaller so three-digit
  /// pounds fit: 48 / 72, the same line as kg so the box keeps its height.
  static final TextStyle readoutImperial = _style(48, 72, _bold)
      .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

/// Letter spacing a call site may use.
abstract final class AppLetterSpacing {
  /// Big display numbers in hand boxes, pulled tight so three digits fit.
  static const double tightNumbers = -2;
}

/// Weights a call site may use.
abstract final class AppFontWeight {
  /// Stresses a few words inside body or label text. Titles, headlines and
  /// display numbers already carry their weight.
  static const FontWeight emphasis = FontWeight.w600;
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
