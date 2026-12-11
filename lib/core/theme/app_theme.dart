import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

import 'border_radius.dart';
import 'colors.dart';
import 'component_heights.dart';
import 'icon_sizes.dart';
import 'opacity.dart';
import 'spacing.dart';
import 'typography.dart';

// Export all design tokens for easy access
export 'border_radius.dart';
export 'bottom_bar_geometry.dart';
export 'colors.dart';
export 'component_heights.dart';
export 'device_palette.dart';
export 'durations.dart';
export 'effects.dart';
export 'icon_sizes.dart';
export 'notification_tone.dart';
export 'opacity.dart';
export 'responsive_helpers.dart';
export 'spacing.dart';
export 'typography.dart';

/// The app's only theme (dark).
///
/// Material roles keep their Material meaning: [ColorScheme.primary] is the
/// white used for text, icons and primary buttons; [ColorScheme.secondary] is
/// the orange accent; [ColorScheme.tertiary] is the gold active state;
/// [ColorScheme.surface] is the dark page colour Material falls back to
/// (menus, pickers); [ColorScheme.error] is the app's one red. The grey of
/// floating controls is [AppColors.control]. Brand colours with no Material
/// role are in [AppColors].
abstract final class AppTheme {
  static const ColorScheme colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFFFFFFF),
    onPrimary: Color(0xFF000000),
    primaryContainer: AppColors.backgroundTop,
    onPrimaryContainer: Color(0xFFFFFFFF),
    secondary: AppColors.accent,
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: AppColors.backgroundBottom,
    onSecondaryContainer: Color(0xFFFFFFFF),
    tertiary: AppColors.gold300,
    onTertiary: Color(0xFF000000),
    tertiaryContainer: AppColors.gold700,
    onTertiaryContainer: Color(0xFFFFFFFF),
    error: AppColors.danger,
    onError: Color(0xFF000000),
    errorContainer: Color(0xFFB1384E),
    onErrorContainer: Color(0xFFFFFFFF),
    surface: AppColors.backgroundTop,
    onSurface: Color(0xFFFFFFFF),
    onSurfaceVariant: AppColors.textSecondary,
    surfaceDim: Color(0xFF060606),
    surfaceBright: Color(0xFF2C2C2C),
    surfaceContainerLowest: Color(0xFF010101),
    surfaceContainerLow: Color(0xFF0E0E0E),
    surfaceContainer: Color(0xFF151515),
    surfaceContainerHigh: Color(0xFF1D1D1D),
    surfaceContainerHighest: Color(0xFF282828),
    outline: Color(0xFF777777),
    outlineVariant: Color(0xFF414141),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE6E6E6),
    onInverseSurface: Color(0xFF1D1D1D),
    inversePrimary: AppColors.backgroundTop,
    surfaceTint: Color(0xFFFFFFFF),
  );

  /// Every button is 48 tall (as the bottom bar's), 64 wide at least.
  static const Size _buttonMinimumSize =
      Size(AppSpacing.xxxl, AppComponentHeights.buttonMedium);

  static ThemeData build() {
    final base = FlexThemeData.dark(
      colorScheme: colorScheme,
      useMaterial3: true,
      fontFamily: AppTextTheme.fontFamily,
      textTheme: AppTextTheme.textTheme,
    );

    return base.copyWith(
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: _buttonMinimumSize,
          textStyle: AppTextTheme.textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: _buttonMinimumSize,
          foregroundColor: colorScheme.primary,
          side: BorderSide(
            color: colorScheme.primary.withValues(alpha: AppOpacity.x50),
          ),
          textStyle: AppTextTheme.textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: _buttonMinimumSize,
          foregroundColor: colorScheme.primary,
          textStyle: AppTextTheme.textTheme.labelLarge,
        ),
      ),
      // Text inputs sit in a FormFieldSurface, which draws the box; the
      // field itself only pads its text.
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        contentPadding: AppEdgeInsets.formField,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        hintStyle: AppTextTheme.textTheme.bodyLarge?.copyWith(
          color: colorScheme.primary.withValues(alpha: AppOpacity.x50),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.cardSurface,
        contentTextStyle: AppTextTheme.textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface,
        ),
        actionTextColor: AppColors.gold300,
      ),
      // Pills: filters, quick actions. Selected chips take the gold
      // (tertiary) active state.
      // A chip paints on the theme's canvas colour, so its
      // fill must be opaque: the same as a 10% white or gold tint on the
      // background.
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Color.alphaBlend(
                  colorScheme.tertiary.withValues(alpha: AppOpacity.x10),
                  AppColors.backgroundTop,
                )
              : AppColors.cardSurface,
        ),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? colorScheme.tertiary
                : colorScheme.primary.withValues(alpha: AppOpacity.x30),
          ),
        ),
        labelStyle: AppTextTheme.textTheme.labelLarge?.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colorScheme.tertiary
                : colorScheme.primary,
          ),
        ),
        iconTheme: IconThemeData(
          color: colorScheme.primary,
          size: AppIconSizes.sm,
        ),
        deleteIconColor: colorScheme.tertiary,
        showCheckmark: false,
        shape: const StadiumBorder(),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.cardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppBorderRadii.lg),
      ),
    );
  }
}
