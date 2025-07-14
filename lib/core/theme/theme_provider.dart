import 'package:flutter/material.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/profile/presentation/controllers/profile_controller.dart';

// Export all design tokens for easy access
export 'spacing.dart';
export 'border_radius.dart';
export 'icon_sizes.dart';
export 'durations.dart';
export 'component_heights.dart';
export 'responsive_helpers.dart';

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
    fontFamily: 'Montserrat',
  );
}

@riverpod
ThemeData darkTheme(Ref ref) {
  final scheme = ref.watch(colorSchemeControllerProvider);
  return FlexThemeData.dark(
    scheme: scheme,
    useMaterial3: true,
    fontFamily: 'Montserrat',
  );
}

@riverpod
ThemeData authLightTheme(Ref ref) {
  return FlexThemeData.light(
    scheme: FlexScheme.custom,
    colors: const FlexSchemeColor(
      // Auth-specific light theme colors - darker again for better white text contrast
      primary: Color(0xFFFFFFFF),           // Auth white text/borders
      primaryContainer: Color(0xFFA3AAB9),  // Darker blue-gray (was #BBC2D1)
      secondary: Color(0xFFB2A8A1),         // Darker warm beige (was #CAC0B9)
      secondaryContainer: Color(0xFFFF6B35), // Auth accent orange (unchanged)
      tertiary: Color(0xFFFFFFFF),          // Light input backgrounds
      tertiaryContainer: Color(0xFF9A9FA8), // Medium gray for disabled states
    ),
    useMaterial3: true,
    fontFamily: 'Montserrat',
  );
}

@riverpod
ThemeData authDarkTheme(Ref ref) {
  return FlexThemeData.dark(
    scheme: FlexScheme.custom,
    colors: const FlexSchemeColor(
      // Auth-specific dark theme colors (original design)
      primary: Color(0xFFFFFFFF),           // Auth white text/borders
      primaryContainer: Color(0xFF282b32),  // Auth gradient start (dark blue-gray)
      secondary: Color(0xFF443e3b),         // Auth gradient end (dark brown)
      secondaryContainer: Color(0xFFFF6B35), // Auth accent orange
      tertiary: Color(0xFF000000),          // Dark input backgrounds
      tertiaryContainer: Color(0xFF808080), // Auth disabled states
    ),
    useMaterial3: true,
    fontFamily: 'Montserrat',
  );
}

@riverpod
bool isAuthenticationFlow(Ref ref) {
  final isAuthenticated = ref.watch(isAuthenticatedProvider);
  
  // If not authenticated, definitely in auth flow
  if (!isAuthenticated) {
    return true;
  }
  
  // If authenticated, check if onboarding is complete
  final profileState = ref.watch(profileControllerProvider);
  
  // If we have a profile, check if onboarding is complete
  if (profileState.profile != null) {
    return !profileState.profile!.onboardComplete;
  }
  
  // If profile is loading or null, assume we're still in auth flow
  return true;
}

@riverpod
ThemeData currentLightTheme(Ref ref) {
  final isAuthFlow = ref.watch(isAuthenticationFlowProvider);
  return isAuthFlow 
    ? ref.watch(authLightThemeProvider)  // Custom auth FlexColorScheme
    : ref.watch(lightThemeProvider);      // User's chosen FlexColorScheme
}

@riverpod
ThemeData currentDarkTheme(Ref ref) {
  final isAuthFlow = ref.watch(isAuthenticationFlowProvider);
  return isAuthFlow 
    ? ref.watch(authDarkThemeProvider)   // Custom auth FlexColorScheme  
    : ref.watch(darkThemeProvider);       // User's chosen FlexColorScheme
}