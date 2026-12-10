import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_info_card.dart';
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
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
              ),
              child: Column(
                children: [
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent)),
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

                      SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      // Pair Device button
                      const PairDeviceButton(),
                    ],
                  ),
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.chartBaseline)),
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
                    left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                    right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                    top: 0,
                    bottom: BottomBarGeometry.of(context).contentClearance,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
              // A reload keeps the loaded profile on screen (its card would
              // otherwise be rebuilt and reload the grades on every visit)
              if (profileState.isLoading && profileState.profile == null)
                const Center(
                  child: Padding(
                    padding: AppEdgeInsets.xl,
                    child: CircularProgressIndicator(),
                  ),
                )
              // A loaded profile stays on screen: an error from an action
              // (a picture upload, a setting) is reported where it happened
              else if (profileState.profile != null)
                ProfileInfoCard(
                  profile: profileState.profile!,
                  isMetricUnits: profileState.isMetricUnits,
                )
              else if (profileState.error != null)
                _buildErrorWidget(profileState.error!)
              else if (currentUser != null)
                _buildNoProfileWidget()
              else
                _buildNotSignedInWidget(),
              AppSizedBox.heightLg,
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
            AppSizedBox.heightMd,
            Text(
              ProfileStrings.errorLoadingProfile,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
            AppSizedBox.heightSm,
            Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: AppOpacity.x70),
                  ),
              textAlign: TextAlign.center,
            ),
            AppSizedBox.heightMd,
            FilledButton(
              onPressed: _loadProfile,
              child: const Text(AppStrings.retry),
            ),
          ],
        ),
),
);
  }

  Widget _buildNoProfileWidget() {
    return Padding(
padding: AppEdgeInsets.md,
child: GlassCard(
padding: AppEdgeInsets.md,
child: Column(
          children: [
            Icon(
              Icons.person_add_outlined,
              size: AppIconSizes.xl,
              color: Theme.of(context).colorScheme.primary,
            ),
            AppSizedBox.heightMd,
            Text(
              ProfileStrings.completeYourProfile,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            AppSizedBox.heightSm,
            Text(
              ProfileStrings.setUpYourProfileTo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: AppOpacity.x70),
                  ),
              textAlign: TextAlign.center,
            ),
            AppSizedBox.heightMd,
            Text(
              ProfileStrings.profileSetupIsCurrentlyDisabled,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: AppOpacity.x50),
              ),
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
            AppSizedBox.heightMd,
            Text(
              ProfileStrings.signInRequired,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            AppSizedBox.heightSm,
            Text(
              ProfileStrings.pleaseSignInToAccess,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: AppOpacity.x70),
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
),
);
  }

}
