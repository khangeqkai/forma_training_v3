import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/component_heights.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../navigation/domain/entities/navigation_state.dart';
import '../../../navigation/presentation/controllers/navigation_controller.dart';

/// Round Profile button in the Home header. It matches the connection pill
/// next to it: same height and the same see-through fill and outline.
class ProfileAvatarButton extends ConsumerWidget {
  const ProfileAvatarButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    const size = AppComponentHeights.buttonMedium;

    return Semantics(
      button: true,
      label: 'Profile',
      excludeSemantics: true,
      child: Tooltip(
        message: 'Profile',
        excludeFromSemantics: true,
        child: SizedBox(
          width: size,
          height: size,
          child: Material(
            color: colorScheme.primary.withValues(alpha: 0.1),
            shape: CircleBorder(
              side: BorderSide(
                color: colorScheme.primary.withValues(alpha: 0.5),
              ),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                HapticFeedback.selectionClick();
                ref
                    .read(navigationControllerProvider.notifier)
                    .changeTab(AppTab.profile);
              },
              child: Icon(
                Icons.person,
                size: ResponsiveUtils.responsiveIconSize(context, 24),
                color: colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
