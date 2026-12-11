import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_info_card.dart';
import '../widgets/profile_info_placeholder.dart';
import '../../../../core/widgets/insight_placeholder.dart';
import '../widgets/profile_menu_list_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_strings.dart';
import '../profile_strings.dart';
import '../../../../core/widgets/glass_card.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfile();
    });
  }

  Future<void> _loadProfile() async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser != null) {
      await ref.read(profileControllerProvider.notifier).getProfile(currentUser.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileControllerProvider);
    final currentUser = ref.watch(currentUserProvider);

        return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false, // Let MainNavigationPage handle bottom padding
        child: Column(
          children: [
            // Header section with title and pair device button
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageContent,
              ),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.pageContent),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Title - give it more space
                      Expanded(
                        child: Text(
                          AppStrings.profile,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),

                      const SizedBox(width: AppSpacing.md),
                      // Pair Device button
                      const PairDeviceButton(),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),

            // Scrollable content
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadProfile,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(
                    left: AppSpacing.md,
                    right: AppSpacing.md,
                    top: 0,
                    bottom: BottomBarGeometry.of(context).contentClearance,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
              // A reload keeps the loaded profile on screen (its card would
              // otherwise be rebuilt and reload the grades on every visit)
              ContentSwap(
                child: profileState.isLoading && profileState.profile == null
                    ? const ProfileInfoPlaceholder(key: ValueKey('loading'))
                    // A loaded profile stays on screen: an error from an
                    // action (a picture upload, a setting) is reported where
                    // it happened
                    : profileState.profile != null
                        ? ProfileInfoCard(
                            key: const ValueKey('content'),
                            profile: profileState.profile!,
                            isMetricUnits: profileState.isMetricUnits,
                          )
                        : KeyedSubtree(
                            key: const ValueKey('problem'),
                            child: profileState.error != null
                                ? _buildErrorWidget(profileState.error!)
                                // Onboarding makes every user a profile, so
                                // none here means it could not be read: say
                                // so and offer Retry
                                : currentUser != null
                                    ? _buildErrorWidget(
                                        ProfileStrings.profileMissing)
                                    : _buildNotSignedInWidget(),
                          ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const ProfileMenuListWidget(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Padding(
padding: AppEdgeInsets.md,
child: GlassCard(
padding: AppEdgeInsets.md,
child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: AppIconSizes.xl,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              ProfileStrings.errorLoadingProfile,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: _loadProfile,
              child: const Text(AppStrings.retry),
            ),
          ],
        ),
),
);
  }

  Widget _buildNotSignedInWidget() {
    return Padding(
padding: AppEdgeInsets.md,
child: GlassCard(
padding: AppEdgeInsets.md,
child: Column(
          children: [
            Icon(
              Icons.login_outlined,
              size: AppIconSizes.xl,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              ProfileStrings.signInRequired,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              ProfileStrings.pleaseSignInToAccess,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
),
);
  }

}
