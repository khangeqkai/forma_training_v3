import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../navigation/domain/entities/navigation_state.dart';
import '../../../navigation/presentation/controllers/navigation_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';

/// Round avatar in the Home header that opens the Profile tab. Shows the
/// initial of the profile username, or a person icon when there is none.
class ProfileAvatarButton extends ConsumerWidget {
  const ProfileAvatarButton({super.key});

  static const double _size = 40;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final username = ref.watch(
      profileControllerProvider.select((state) => state.profile?.username),
    );
    final hasName = username != null && username.trim().isNotEmpty;

    return Semantics(
      button: true,
      label: 'Profile',
      excludeSemantics: true,
      child: Tooltip(
        message: 'Profile',
        excludeFromSemantics: true,
        child: SizedBox(
          width: _size,
          height: _size,
          child: Material(
            color: colorScheme.surface,
            shape: const CircleBorder(),
            elevation: AppSpacing.xs,
            shadowColor: colorScheme.shadow.withValues(alpha: 0.2),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                HapticFeedback.selectionClick();
                ref
                    .read(navigationControllerProvider.notifier)
                    .changeTab(AppTab.profile);
              },
              child: Center(
                child: hasName
                    ? Text(
                        username.trim().characters.first.toUpperCase(),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                              fontSize: GridTypography.size16 *
                                  ResponsiveUtils.responsiveFontScale(context),
                              height: GridTypography.height16,
                            ),
                      )
                    : Icon(
                        Icons.person,
                        size: ResponsiveUtils.responsiveIconSize(context, 24),
                        color: colorScheme.onSurface,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
