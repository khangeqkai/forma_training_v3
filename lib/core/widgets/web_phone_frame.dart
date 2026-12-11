import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Width of the phone-sized column shown on wide web windows.
///
/// Divisible by 8 and below the 600 mobile breakpoint so the app uses its
/// phone layouts.
const double kWebPhoneFrameWidth = 480;

/// Shows the app in a centered phone-width column on wide web windows.
///
/// The app sizes itself from `MediaQuery.size`, so on a desktop browser the
/// phone layout would stretch across the whole window. This widget overrides
/// the `MediaQuery` size with the column size so everything inside lays out
/// as on a phone. The window around the column carries the app's background
/// gradient, so the column reads as the app rather than a letterbox. It does
/// nothing on native platforms or narrow windows.
class WebPhoneFrame extends StatelessWidget {
  const WebPhoneFrame({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    if (!kIsWeb || mediaQuery.size.width <= kWebPhoneFrameWidth) {
      return child;
    }

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Center(
        child: SizedBox(
          width: kWebPhoneFrameWidth,
          child: ClipRect(
            child: MediaQuery(
              data: mediaQuery.copyWith(
                size: Size(kWebPhoneFrameWidth, mediaQuery.size.height),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
