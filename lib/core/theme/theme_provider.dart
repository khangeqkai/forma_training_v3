import 'package:flutter/material.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Export all design tokens for easy access
export 'spacing.dart';
export 'border_radius.dart';
export 'icon_sizes.dart';
export 'durations.dart';
export 'component_heights.dart';

part 'theme_provider.g.dart';

@riverpod
class ThemeController extends _$ThemeController {
  @override
  ThemeMode build() {
    return ThemeMode.system;
  }

  void setThemeMode(ThemeMode mode) {
    state = mode;
  }

  void toggleTheme() {
    state = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  }
}

@riverpod
class ColorSchemeController extends _$ColorSchemeController {
  @override
  FlexScheme build() {
    return FlexScheme.blackWhite;
  }

  void setColorScheme(FlexScheme scheme) {
    state = scheme;
  }
}

@riverpod
ThemeData lightTheme(Ref ref) {
  final scheme = ref.watch(colorSchemeControllerProvider);
  return FlexThemeData.light(
    scheme: scheme,
    useMaterial3: true,
    fontFamily: 'Outfit',
  );
}

@riverpod
ThemeData darkTheme(Ref ref) {
  final scheme = ref.watch(colorSchemeControllerProvider);
  return FlexThemeData.dark(
    scheme: scheme,
    useMaterial3: true,
    fontFamily: 'Outfit',
  );
}